data "aws_iam_policy_document" "ec2_assume"{
    statement {
      actions = = ["sts:AssumeRole"]
      principals {
        type = "Service"
        identifiers = ["ec2.amazon.com"]
      }
    }
}

# role 생성