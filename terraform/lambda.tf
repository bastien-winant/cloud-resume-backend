# REUSEABLE PERMISSIONS
# PERMISSION FOR LAMBDA SERVICE TO ASSUME A ROLE
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    sid = "LambdaAssumeRole"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# PERMISSION TO CREATE A LOG GROUP IN THE REGION/ACCOUNT
data "aws_iam_policy_document" "create_log_group" {
  statement {
    sid = "CreateRegionalLogGroup"
    effect = "Allow"

    actions = ["logs:CreateLogGroup"]
    resources = [
      format("arn:aws:logs:%s:%s:*", data.aws_region.current.region, data.aws_caller_identity.current.account_id)
    ]
  }
}

data "aws_iam_policy_document" "api_event_firehose_put_lambda_policy_doc" {
  source_policy_documents = [
    data.aws_iam_policy_document.create_log_group.json
  ]

  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      format(
        "arn:aws:logs:%s:%s:log-group:/aws/lambda/%s:*",
        data.aws_region.current.region,
        data.aws_caller_identity.current.account_id,
        local.api_event_firehose_put_lambda
      )
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "firehose:PutRecord"
    ]
    resources = [
      format(
        "arn:aws:firehose:%s:%s:deliverystream/%s",
        data.aws_region.current.region,
        data.aws_caller_identity.current.account_id,
        local.api_event_firehose_stream
      )
    ]
  }
}

resource "aws_iam_policy" "api_event_firehose_put_lambda_policy" {
  name_prefix = local.api_event_firehose_put_lambda
  policy = aws_iam_policy_document.api_event_firehose_put_lambda_policy_doc.json
}

resource "aws_iam_role" "api_event_firehose_put_lambda_role" {
  name_prefix = local.api_event_firehose_put_lambda
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role 
}

resource "aws_iam_policy_attachment" "api_event_firehose_put_lambda_role_attach" {
  name = "${local.api_event_firehose_put_lambda}-policy-attachment"
  roles = [ aws_iam_role.api_event_firehose_put_lambda_role.name ]
  policy_arn = aws_iam_policy.api_event_firehose_put_lambda_policy.arn
}