# The name of this view in Looker is "Post History"
view: post_history {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.post_history` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "Comment" in Explore.

  dimension: comment {
    type: string
    description: "Comment for the history event"
    sql: ${TABLE}.comment ;;
  }
  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: creation {
    type: time
    description: "Date the history event was created"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.creation_date ;;
  }

  dimension: id {
    type: number
    description: "Post history ID"
    sql: ${TABLE}.id ;;
  }

  dimension: post_history_type_id {
    type: number
    description: "Post history type ID"
    sql: ${TABLE}.post_history_type_id ;;
  }

  dimension: post_id {
    type: number
    description: "Post ID"
    sql: ${TABLE}.post_id ;;
  }

  dimension: revision_guid {
    type: string
    description: "Revision GUID"
    sql: ${TABLE}.revision_guid ;;
  }

  dimension: text {
    type: string
    description: "Text of the post"
    sql: ${TABLE}.text ;;
  }

  dimension: user_id {
    type: number
    description: "User ID"
    sql: ${TABLE}.user_id ;;
  }
  measure: count {
    type: count
  }
}
