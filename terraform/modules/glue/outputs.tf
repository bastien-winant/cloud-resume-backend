output "database_name" {
  description = "Name of the Glue Catalog database"
  value = aws_glue_catalog_database.database.name
}

output "table_name" {
  description = "Name of the Glue Catalog table"
  value = aws_glue_catalog_table.table.name
}