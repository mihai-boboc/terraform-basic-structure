output "all_arns"{
    value = values(aws_iam_user.example)[*].arn
    description = "the ARN numbers of all the users"
}

output "all_users"{
    value =  aws_iam_user.example
}