resource "aws_glue_catalog_database" "database" {
  name = var.database_name
}

resource "aws_glue_catalog_table" "table" {
  name          = var.table_name
  database_name = aws_glue_catalog_database.database.name

  table_type = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL              = "TRUE"
    "parquet.compression" = "SNAPPY"
  }

  storage_descriptor {
    location      = "s3://${var.bucket_name}/logs"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      name                  = "parquet-serializer"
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
      name = "time"
      type = "string"
    }

    columns {
      name = "epoch"
      type = "bigint"
    }

    columns {
      name = "sourceip"
      type = "string"
    }

    columns {
      name = "useragent"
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
}