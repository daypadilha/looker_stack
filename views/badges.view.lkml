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
    description: "Badge class"
    sql: ${TABLE}.class ;;
  }
  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: date {
    type: time
    description: "Date the badge was awarded"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.date ;;
  }

  dimension: id {
    type: number
    description: "Badge ID"
    sql: ${TABLE}.id ;;
  }

  dimension: name {
    type: string
    description: "Badge Name"
    sql: ${TABLE}.name ;;
  }

  dimension: tag_based {
    type: yesno
    description: "Is the badge tag-based?"
    sql: ${TABLE}.tag_based ;;
  }

  dimension: user_id {
    type: number
    description: "User ID"
    sql: ${TABLE}.user_id ;;
  }
  measure: count {
    type: count
    drill_fields: [name]
  }
}
