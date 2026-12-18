data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRole"
    ]
    principals {
      type = "Service"
      identifiers = [
        "ec2.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "${local.common_tags.Project}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-ec2-role"
    }
  )
}

# Attach AWS managed policy for SSM (Session Manager)
resource "aws_iam_role_policy_attachment" "ssm_managed" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach AWS managed policy for CloudWatch
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}



data "aws_iam_policy_document" "permissions" {
  statement {
    sid    = "Allow EC2 instances to read secrets from Secrets Manager"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = var.secrets_arns
  }
}

resource "aws_iam_role_policy" "secrets_manager" {
  name = "${local.common_tags.Project}-secrets-inline-policy"
  role = aws_iam_role.ec2_role.id
  policy = data.aws_iam_policy_document.permissions.json
}


resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${local.common_tags.Project}-ec2-role-ec2-instance-profile"
  role = aws_iam_role.ec2_role.name

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-ec2-instance-profile"
    }
  )
}