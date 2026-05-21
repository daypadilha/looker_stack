# The name of this view in Looker is "Tags"
view: tags {
  # The sql_table_name parameter indicates the underlying database table
  # to be used for all fields in this view.
  sql_table_name: `dataform.tags` ;;

  # No primary key is defined for this view. In order to join this view in an Explore,
  # define primary_key: yes on a dimension that has no repeated values.

    # Here's what a typical dimension looks like in LookML.
    # A dimension is a groupable field that can be used to filter query results.
    # This dimension will be called "Count Tags" in Explore.

  dimension: count_tags {
    type: number
    description: "Tag count"
    sql: ${TABLE}.count ;;
  }

  dimension: excerpt_post_id {
    type: number
    description: "Excerpt post ID"
    sql: ${TABLE}.excerpt_post_id ;;
  }

  dimension: id {
    primary_key: yes
    type: number
    description: "Tag ID"
    sql: ${TABLE}.id ;;
  }

  dimension: tag_name {
    type: string
    description: "Tag name"
    sql: ${TABLE}.tag_name ;;
  }

  dimension: wiki_post_id {
    type: number
    description: "Wiki post ID"
    sql: ${TABLE}.wiki_post_id ;;
  }
  measure: count {
    type: count
    drill_fields: [tag_name]
  }
}
