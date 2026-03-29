resource "aws_iam_role" "security_gate_role" {
  name = "skyshift-security-gate-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17", Statement = [{
      Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "security_gate_policy" {
  role = aws_iam_role.security_gate_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Action = ["ecr:DescribeImageScanFindings"], Resource = [aws_ecr_repository.app.arn], Effect = "Allow" },
      { Action = ["codepipeline:PutJobSuccessResult", "codepipeline:PutJobFailureResult"], Resource = ["*"], Effect = "Allow" },
      { Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"], Resource = ["arn:aws:logs:*:*:*"], Effect = "Allow" }
    ]
  })
}

data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "../lambda/security_gate.py"
  output_path = "security_gate.zip"
}

resource "aws_lambda_function" "security_gate" {
  filename      = data.archive_file.lambda_zip.output_path
  function_name = "skyshift-security-gate"
  role          = aws_iam_role.security_gate_role.arn
  handler       = "security_gate.lambda_handler"
  runtime       = "python3.11"
}
