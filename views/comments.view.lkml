# The name of this view in Looker is "Comments"
view: comments {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.comments` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: creation {
    type: time
    description: "Date the comment was created"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.creation_date ;;
  }
    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "ID" in Explore.

  dimension: id {
    type: number
    description: "Comment ID"
    sql: ${TABLE}.id ;;
  }

  dimension: post_id {
    type: number
    description: "Post ID"
    sql: ${TABLE}.post_id ;;
  }

  dimension: score {
    type: number
    description: "Comment score"
    sql: ${TABLE}.score ;;
  }

  dimension: text {
    type: string
    description: "Comment text"
    sql: ${TABLE}.text ;;
  }

  dimension: user_display_name {
    type: string
    description: "User display name"
    sql: ${TABLE}.user_display_name ;;
  }

  dimension: user_id {
    type: number
    description: "User ID"
    sql: ${TABLE}.user_id ;;
  }
  measure: count {
    type: count
    drill_fields: [user_display_name]
  }
}
