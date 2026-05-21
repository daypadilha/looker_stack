# The name of this view in Looker is "Post Links"
view: post_links {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.post_links` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: creation {
    type: time
    description: "Date the link was created"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.creation_date ;;
  }
    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "ID" in Explore.

  dimension: id {
    type: number
    description: "Post link ID"
    sql: ${TABLE}.id ;;
  }

  dimension: link_type_id {
    type: number
    description: "Link type ID"
    sql: ${TABLE}.link_type_id ;;
  }

  dimension: post_id {
    type: number
    description: "Post ID"
    sql: ${TABLE}.post_id ;;
  }

  dimension: related_post_id {
    type: number
    description: "Related post ID"
    sql: ${TABLE}.related_post_id ;;
  }
  measure: count {
    type: count
  }
}
