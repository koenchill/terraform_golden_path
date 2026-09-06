data "archive_file" "lambda" {
  type        = "zip"
  output_path = "${path.module}/turnon.zip"

  source {
    filename = "index.py"
    content  = <<-EOT
      import boto3
      import os

      def handler(event, context):
          ids = [i for i in os.environ.get("INSTANCE_IDS", "").split(",") if i]
          if not ids:
              return {"started": []}
          boto3.client("ec2").start_instances(InstanceIds=ids)
          return {"started": ids}
    EOT
  }
}

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ec2" {
  statement {
    actions   = ["ec2:StartInstances", "ec2:DescribeInstances"]
    resources = ["*"]
  }
  statement {
    actions   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["*"]
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.function_name}-policy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.ec2.json
}

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  role             = aws_iam_role.this.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  timeout          = 60

  environment {
    variables = {
      INSTANCE_IDS = join(",", var.instances)
      ACCOUNT_ID   = var.account_id
    }
  }

  tags = var.tags
}

resource "aws_cloudwatch_event_rule" "this" {
  name                = "${var.function_name}-schedule"
  schedule_expression = var.cron
  is_enabled          = var.enable
  tags                = var.tags
}

resource "aws_cloudwatch_event_target" "this" {
  rule = aws_cloudwatch_event_rule.this.name
  arn  = aws_lambda_function.this.arn
}

resource "aws_lambda_permission" "events" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.this.arn
}
