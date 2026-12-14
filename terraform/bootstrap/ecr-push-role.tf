#########################################
#      CI role: push images to ECR      #
#########################################

# Who may assume this role: ONLY workflows running on the main branch.
# A PR token carries a different "sub" (repo:...:pull_request), so AWS rejects it.
data "aws_iam_policy_document" "github_assume_role_main" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    # The token must be issued for AWS STS, not for another service.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # This repository, main branch only.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repository}:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "github_ecr_push" {
  name               = "github-actions-ecr-push"
  description        = "Assumed by GitHub Actions on main to push app images to ECR"
  assume_role_policy = data.aws_iam_policy_document.github_assume_role_main.json
}

data "aws_iam_policy_document" "ecr_push" {
  # Registry login token. AWS does not allow scoping this to a single repository.
  statement {
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # Upload layers and the image manifest: devops-app repository only.
  statement {
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
    ]
    resources = [aws_ecr_repository.app.arn]
  }
}

resource "aws_iam_role_policy" "ecr_push" {
  name   = "ecr-push-devops-app"
  role   = aws_iam_role.github_ecr_push.id
  policy = data.aws_iam_policy_document.ecr_push.json
}
