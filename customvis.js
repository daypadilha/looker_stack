looker.plugins.visualizations.add({

  // ------------------------------------------------------------------
  // STATIC OPTIONS
  // Per-metric color options are added dynamically in updateAsync()
  // via `registerOptions`, since we don't know the metrics up front.
  // ------------------------------------------------------------------
  options: {
    default_color: {
      type: "array",
      label: "Default Bar Color",
      display: "color",
      default: ["#4285F4"],
      section: "Style",
      order: 1
    },
    show_legend: {
      type: "boolean",
      label: "Show Legend",
      default: true,
      section: "Style",
      order: 2
    },
    show_labels: {
      type: "boolean",
      label: "Show Value Labels",
      default: true,
      section: "Style",
      order: 3
    },
    bar_gap: {
      type: "number",
      label: "Gap Between Bar Groups (%)",
      display: "range",
      min: 0,
      max: 80,
      default: 30,
      section: "Style",
      order: 4
    }
  },

  // ------------------------------------------------------------------
  // CREATE — runs once
  // ------------------------------------------------------------------
  create: function (element, config) {
    element.innerHTML = "";

    const style = document.createElement("style");
    style.innerHTML = `
      .lkr-bar-vis { width: 100%; height: 100%; font-family: 'Google Sans', Roboto, Arial, sans-serif; position: relative; box-sizing: border-box; }
      .lkr-bar-vis svg { width: 100%; height: 100%; overflow: visible; }
      .lkr-bar-vis .bar { cursor: pointer; transition: opacity 0.15s ease; }
      .lkr-bar-vis .bar:hover { opacity: 0.75; }
      .lkr-bar-vis .axis-label { fill: #6b7280; font-size: 11px; }
      .lkr-bar-vis .value-label { fill: #374151; font-size: 10px; text-anchor: middle; }
      .lkr-bar-vis .dim-label { fill: #374151; font-size: 11px; text-anchor: middle; }
      .lkr-bar-vis .gridline { stroke: #e5e7eb; stroke-width: 1; shape-rendering: crispEdges; }
      .lkr-tooltip {
        position: absolute; pointer-events: none; background: rgba(32,33,36,0.92);
        color: #fff; padding: 6px 10px; border-radius: 4px; font-size: 12px;
        transform: translate(-50%, -110%); white-space: nowrap; z-index: 10; display: none;
      }
      .lkr-legend { display: flex; flex-wrap: wrap; gap: 12px; justify-content: center;
        padding: 4px 0 8px 0; font-size: 12px; color: #374151; }
      .lkr-legend-item { display: flex; align-items: center; gap: 5px; }
      .lkr-legend-swatch { width: 10px; height: 10px; border-radius: 2px; display: inline-block; }
    `;
    element.appendChild(style);

    const container = document.createElement("div");
    container.className = "lkr-bar-vis";

    const legend = document.createElement("div");
    legend.className = "lkr-legend";

    const svgWrap = document.createElement("div");
    svgWrap.style.width = "100%";
    svgWrap.style.height = "calc(100% - 24px)";
    svgWrap.style.position = "relative";
    svgWrap.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg"></svg>`;

    const tooltip = document.createElement("div");
    tooltip.className = "lkr-tooltip";

    container.appendChild(legend);
    container.appendChild(svgWrap);
    container.appendChild(tooltip);
    element.appendChild(container);

    this._el = { container, legend, svgWrap, svg: svgWrap.querySelector("svg"), tooltip };
    // Sensible default palette used to auto-assign colors to metrics
    // that don't have an explicit color option set yet.
    this._palette = ["#4285F4", "#EA4335", "#FBBC04", "#34A853", "#A142F4", "#24C1E0", "#FF6D01", "#9AA0A6"];
  },

  // ------------------------------------------------------------------
  // UPDATE ASYNC — runs on every data/config/resize change
  // ------------------------------------------------------------------
  updateAsync: function (data, element, config, queryResponse, details, done) {
    this.clearErrors();

    const dimensions = queryResponse.fields.dimension_like;
    const measures = queryResponse.fields.measure_like;

    if (!dimensions || dimensions.length === 0) {
      this.addError({ title: "One Dimension Required", message: "This chart requires at least one dimension." });
      return done();
    }
    if (!measures || measures.length === 0) {
      this.addError({ title: "One Measure Required", message: "This chart requires at least one measure." });
      return done();
    }

    // ---- Dynamically register a color option for every metric ----
    // This is what lets a user edit the bar color of each metric
    // individually, after the visualization has been implemented,
    // no matter which/how-many measures the query returns.
    const dynamicOptions = {};
    measures.forEach((m, i) => {
      dynamicOptions["color_" + m.name] = {
        type: "array",
        label: (m.label_short || m.label) + " Color",
        display: "color",
        default: [this._palette[i % this._palette.length]],
        section: "Metric Colors",
        order: 10 + i
      };
    });
    this.trigger("registerOptions", dynamicOptions);

    const dim = dimensions[0];

    // Resolve final color for each measure: explicit per-metric option
    // wins, otherwise fall back to the default_color option, otherwise palette.
    const colorFor = (m, i) => {
      const perMetric = config["color_" + m.name];
      if (perMetric && perMetric[0]) return perMetric[0];
      if (config.default_color && config.default_color[0]) return config.default_color[0];
      return this._palette[i % this._palette.length];
    };

    // ---- Build a simple [{ dimVal, cell, values: [{measure, value, cell}] }] structure ----
    const rows = data.map((row) => {
      return {
        dimCell: row[dim.name],
        values: measures.map((m) => ({
          measure: m,
          cell: row[m.name],
          value: row[m.name] ? row[m.name].value : null
        }))
      };
    });

    this._render(rows, dim, measures, config, colorFor);
    done();
  },

  // ------------------------------------------------------------------
  // RENDER — pure SVG drawing, no external chart library required
  // ------------------------------------------------------------------
  _render: function (rows, dim, measures, config, colorFor) {
    const { legend, svgWrap, svg, tooltip } = this._el;
    const NS = "http://www.w3.org/2000/svg";
    while (svg.firstChild) svg.removeChild(svg.firstChild);

    // ---- Legend ----
    legend.innerHTML = "";
    legend.style.display = config.show_legend === false ? "none" : "flex";
    if (config.show_legend !== false) {
      measures.forEach((m, i) => {
        const item = document.createElement("div");
        item.className = "lkr-legend-item";
        item.innerHTML =
          '<span class="lkr-legend-swatch" style="background:' + colorFor(m, i) + '"></span>' +
          '<span>' + (m.label_short || m.label) + "</span>";
        legend.appendChild(item);
      });
    }

    const width = svgWrap.clientWidth || 600;
    const height = svgWrap.clientHeight || 300;
    svg.setAttribute("viewBox", "0 0 " + width + " " + height);

    const margin = { top: 16, right: 16, bottom: 42, left: 56 };
    const plotW = Math.max(10, width - margin.left - margin.right);
    const plotH = Math.max(10, height - margin.top - margin.bottom);

    const maxVal = Math.max(
      0,
      ...rows.flatMap((r) => r.values.map((v) => (typeof v.value === "number" ? v.value : 0)))
    );
    const niceMax = maxVal === 0 ? 1 : maxVal * 1.1;

    const g = document.createElementNS(NS, "g");
    g.setAttribute("transform", "translate(" + margin.left + "," + margin.top + ")");
    svg.appendChild(g);

    // ---- Gridlines + Y axis ----
    const ticks = 4;
    for (let t = 0; t <= ticks; t++) {
      const val = (niceMax / ticks) * t;
      const y = plotH - (val / niceMax) * plotH;
      const line = document.createElementNS(NS, "line");
      line.setAttribute("class", "gridline");
      line.setAttribute("x1", 0);
      line.setAttribute("x2", plotW);
      line.setAttribute("y1", y);
      line.setAttribute("y2", y);
      g.appendChild(line);

      const label = document.createElementNS(NS, "text");
      label.setAttribute("class", "axis-label");
      label.setAttribute("x", -8);
      label.setAttribute("y", y + 3);
      label.setAttribute("text-anchor", "end");
      label.textContent = this._formatNum(val);
      g.appendChild(label);
    }

    // ---- Bars ----
    const groupGapPct = (config.bar_gap != null ? config.bar_gap : 30) / 100;
    const groupWidth = plotW / rows.length;
    const groupPadding = groupWidth * groupGapPct;
    const innerWidth = Math.max(1, groupWidth - groupPadding);
    const barWidth = innerWidth / measures.length;

    rows.forEach((row, ri) => {
      const groupX = ri * groupWidth + groupPadding / 2;

      row.values.forEach((v, mi) => {
        const val = typeof v.value === "number" ? v.value : 0;
        const barH = (val / niceMax) * plotH;
        const x = groupX + mi * barWidth;
        const y = plotH - barH;

        const rect = document.createElementNS(NS, "rect");
        rect.setAttribute("class", "bar");
        rect.setAttribute("x", x + barWidth * 0.08);
        rect.setAttribute("y", y);
        rect.setAttribute("width", Math.max(1, barWidth * 0.84));
        rect.setAttribute("height", Math.max(0, barH));
        rect.setAttribute("fill", colorFor(v.measure, mi));
        rect.setAttribute("rx", 2);

        const vis = this;
        rect.addEventListener("mousemove", (evt) => {
          tooltip.style.display = "block";
          tooltip.style.left = evt.offsetX + "px";
          tooltip.style.top = evt.offsetY + "px";
          tooltip.innerHTML =
            "<strong>" + LookerCharts.Utils.textForCell(row.dimCell) + "</strong><br/>" +
            (v.measure.label_short || v.measure.label) + ": " +
            LookerCharts.Utils.textForCell(v.cell);
        });
        rect.addEventListener("mouseleave", () => { tooltip.style.display = "none"; });
        rect.addEventListener("click", (evt) => {
          const links = (v.cell && v.cell.links) || (row.dimCell && row.dimCell.links) || [];
          if (links.length) {
            LookerCharts.Utils.openDrillMenu({ links: links, event: evt });
          }
        });

        g.appendChild(rect);

        if (config.show_labels !== false && val > 0) {
          const lbl = document.createElementNS(NS, "text");
          lbl.setAttribute("class", "value-label");
          lbl.setAttribute("x", x + barWidth / 2);
          lbl.setAttribute("y", y - 4);
          lbl.textContent = this._formatNum(val);
          g.appendChild(lbl);
        }
      });

      const dimLabel = document.createElementNS(NS, "text");
      dimLabel.setAttribute("class", "dim-label");
      dimLabel.setAttribute("x", groupX + innerWidth / 2);
      dimLabel.setAttribute("y", plotH + 18);
      dimLabel.textContent = LookerCharts.Utils.textForCell(row.dimCell);
      g.appendChild(dimLabel);
    });

    // Baseline
    const baseline = document.createElementNS(NS, "line");
    baseline.setAttribute("class", "gridline");
    baseline.setAttribute("x1", 0);
    baseline.setAttribute("x2", plotW);
    baseline.setAttribute("y1", plotH);
    baseline.setAttribute("y2", plotH);
    g.appendChild(baseline);
  },

  _formatNum: function (n) {
    if (Math.abs(n) >= 1000000) return (n / 1000000).toFixed(1).replace(/\.0$/, "") + "M";
    if (Math.abs(n) >= 1000) return (n / 1000).toFixed(1).replace(/\.0$/, "") + "K";
    return Math.round(n * 100) / 100 + "";
  }

});
