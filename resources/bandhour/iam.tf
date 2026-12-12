# The app's user. Create its access key by hand, so that the secret does not end
# up in the Terraform state:
#   aws iam create-access-key --user-name bandhour-app
resource "aws_iam_user" "app" {
  name = "bandhour-app"
}

resource "aws_iam_user_policy" "app" {
  name = "send-email"
  user = aws_iam_user.app.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ses:SendEmail", "ses:SendRawEmail"]
        Resource = "*"
        Condition = {
          StringEquals = { "ses:FromAddress" = local.sender }
        }
      },
      {
        # Lets the app confirm the webhook's subscription by itself.
        Effect   = "Allow"
        Action   = "sns:ConfirmSubscription"
        Resource = aws_sns_topic.ses_events.arn
      },
    ]
  })
}
