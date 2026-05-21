# The name of this view in Looker is "Users"
view: users {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.users` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "About Me" in Explore.

  dimension: about_me {
    type: string
    description: "About me"
    sql: ${TABLE}.about_me ;;
  }

  dimension: age {
    type: string
    description: "Age"
    sql: ${TABLE}.age ;;
  }
  # Dates and timestamps can be represented in Looker using a dimension group of type: time.
  # Looker converts dates and timestamps to the specified timeframes within the dimension group.

  dimension_group: creation {
    type: time
    description: "Creation date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.creation_date ;;
  }

  dimension: display_name {
    type: string
    description: "Display name"
    sql: ${TABLE}.display_name ;;
  }

  dimension: down_votes {
    type: number
    description: "Down votes"
    sql: ${TABLE}.down_votes ;;
  }

  dimension: id {
    primary_key: yes
    type: number
    description: "User ID"
    sql: ${TABLE}.id ;;
  }

  dimension_group: last_access {
    type: time
    description: "Last access date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.last_access_date ;;
  }

  dimension: location {
    type: string
    description: "Location"
    sql: ${TABLE}.location ;;
  }

  dimension: profile_image_url {
    type: string
    description: "Profile image URL"
    sql: ${TABLE}.profile_image_url ;;
  }

  dimension: reputation {
    type: number
    description: "Reputation"
    sql: ${TABLE}.reputation ;;
  }

  dimension: up_votes {
    type: number
    description: "Up votes"
    sql: ${TABLE}.up_votes ;;
  }

  dimension: views {
    type: number
    description: "Views"
    sql: ${TABLE}.views ;;
  }

  dimension: website_url {
    type: string
    description: "Website URL"
    sql: ${TABLE}.website_url ;;
  }
  measure: count {
    type: count
    drill_fields: [display_name]
  }
}
