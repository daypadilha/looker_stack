# Define the database connection to be used for this model.
connection: "bq_oficial"

# include all the views
include: "/views/**/*.view.lkml"

# Datagroups define a caching policy for an Explore. To learn more,
# use the Quick Help panel on the right to see documentation.

datagroup: stackoverflow_default_datagroup {
  # sql_trigger: SELECT MAX(id) FROM etl_log;;
  max_cache_age: "1 hour"
}

persist_with: stackoverflow_default_datagroup

explore: users {
  label: "StackOverflow - Análise Consolidada"
  description: "Exploração consolidada para analisar dados de usuários, suas medalhas (badges), posts e tags associadas."

  join: badges {
    type: left_outer
    relationship: one_to_many
    sql_on: ${users.id} = ${badges.user_id} ;;
  }

  join: stackoverflow_posts {
    type: left_outer
    relationship: one_to_many
    sql_on: ${users.id} = ${stackoverflow_posts.owner_user_id} ;;
  }

  join: tags {
    type: left_outer
    relationship: many_to_many
    sql_on: ${stackoverflow_posts.tags} LIKE CONCAT('%', ${tags.tag_name}, '%') ;;
  }
}

