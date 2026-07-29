# The name of this view in Looker is "Stackoverflow Posts"
view: stackoverflow_posts {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.stackoverflow_posts` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "Accepted Answer ID" in Explore.

  dimension: accepted_answer_id {
    type: number
    description: "Accepted answer ID"
    sql: ${TABLE}.accepted_answer_id ;;
  }

  dimension: answer_count {
    type: number
    description: "Answer count"
    sql: ${TABLE}.answer_count ;;
  }

  dimension: body {
    type: string
    description: "Post body"
    sql: ${TABLE}.body ;;
  }

  dimension: comment_count {
    type: number
    description: "Comment count"
    sql: ${TABLE}.comment_count ;;
  }
  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: community_owned {
    type: time
    description: "Community owned date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.community_owned_date ;;
  }

  dimension_group: creation {
    type: time
    description: "Creation date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.creation_date ;;
  }

  dimension: favorite_count {
    type: number
    description: "Favorite count"
    sql: ${TABLE}.favorite_count ;;
  }

  dimension: id {
    primary_key: yes
    type: number
    description: "Post ID"
    sql: ${TABLE}.id ;;
  }

  dimension_group: last_activity {
    type: time
    description: "Last activity date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.last_activity_date ;;
  }

  dimension_group: last_edit {
    type: time
    description: "Last edit date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.last_edit_date ;;
  }

  dimension: last_editor_display_name {
    type: string
    description: "Last editor display name"
    sql: ${TABLE}.last_editor_display_name ;;
  }

  dimension: last_editor_user_id {
    type: number
    description: "Last editor user ID"
    sql: ${TABLE}.last_editor_user_id ;;
  }

  dimension: owner_display_name {
    type: string
    description: "Owner display name"
    sql: ${TABLE}.owner_display_name ;;
  }

  dimension: owner_user_id {
    type: number
    description: "Owner user ID"
    sql: ${TABLE}.owner_user_id ;;
  }

  dimension: parent_id {
    type: number
    description: "Parent ID"
    sql: ${TABLE}.parent_id ;;
  }

  dimension: post_type_id {
    type: number
    description: "Post type ID"
    sql: ${TABLE}.post_type_id ;;
  }

  dimension: score {
    type: number
    description: "Score"
    sql: ${TABLE}.score ;;
  }

  dimension: tags {
    type: string
    description: "Tags"
    sql: ${TABLE}.tags ;;
  }

  dimension: title {
    type: string
    description: "Post title"
    sql: ${TABLE}.title ;;
  }

  dimension: view_count {
    type: number
    description: "View count"
    sql: ${TABLE}.view_count ;;
  }
  measure: count {
    type: count
    drill_fields: [owner_display_name, last_editor_display_name]
  }
  measure: total_title {
    type: count_distinct
    sql: ${title};;
    drill_fields: [creation_year,creation_date]
  }
}
