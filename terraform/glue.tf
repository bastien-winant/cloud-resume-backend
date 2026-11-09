locals {
  glue_catalog  = var.project_name
  glue_database = var.project_name
  glue_table    = "request-events"
}

resource "aws_glue_catalog_database" "database" {
  name = local.glue_database

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

resource "aws_glue_catalog_table" "table" {
  name          = local.glue_table
  database_name = aws_glue_catalog_database.database.name
  description   = "API request event data"

  table_type = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL              = "TRUE"
    "parquet.compression" = "SNAPPY"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.request_events_bucket.id}/logs"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      name                  = "my-stream"
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"

      parameters = {
        "serialization.format" = 1
      }
    }

    columns {
      name = "requestid"
      type = "string"
    }

    columns {
      name = "epoch"
      type = "bigint"
    }

    columns {
      name = "datetime"
      type = "string"
    }

    columns {
      name = "useragent"
      type = "string"
    }

    columns {
      name = "sourceip"
      type = "string"
    }

    columns {
      name = "country"
      type = "string"
    }

    columns {
      name = "countrycode"
      type = "string"
    }

    columns {
      name = "region"
      type = "string"
    }

    columns {
      name = "regionname"
      type = "string"
    }

    columns {
      name = "city"
      type = "string"
    }

    columns {
      name = "zip"
      type = "string"
    }

    columns {
      name = "lat"
      type = "double"
    }

    columns {
      name = "lon"
      type = "double"
    }

    columns {
      name = "timezone"
      type = "string"
    }
  }

  depends_on = [aws_s3_bucket.request_events_bucket]
}