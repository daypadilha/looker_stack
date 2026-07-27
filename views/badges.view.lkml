# The name of this view in Looker is "Badges"
view: badges {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.badges` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "Class" in Explore.

  dimension: class {
    type: number
    label: "Classe"
    description: "Classe da medalha"
    sql: ${TABLE}.class ;;
  }
  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: date {
    type: time
    label: "Data"
    description: "Data em que a medalha foi concedida"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.date ;;
  }

  dimension: id {
    primary_key: yes
    type: number
    label: "ID da Medalha"
    description: "ID da medalha"
    sql: ${TABLE}.id ;;
  }

  dimension: name {
    type: string
    label: "Nome da Medalha"
    description: "Nome da medalha"
    sql: ${TABLE}.name ;;
  }

  dimension: tag_based {
    type: yesno
    label: "Baseado em Tag?"
    description: "Indica se a medalha é baseada em tag"
    sql: ${TABLE}.tag_based ;;
  }

  dimension: user_id {
    type: number
    label: "ID do Usuário"
    description: "ID do usuário"
    sql: ${TABLE}.user_id ;;
  }
  measure: count {
    type: count
    label: "Quantidade"
    description: "Quantidade total de medalhas"
    drill_fields: [name]
  }
}
