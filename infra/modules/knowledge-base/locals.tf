locals {
  policy_documents = {
    fm_access             = aws_iam_policy.iam_policy_fm_access
    s3_access             = aws_iam_policy.iam_policy_s3_access
    cw_acess              = aws_iam_policy.iam_policy_cw_access
    s3_vector_store_acess = aws_iam_policy.iam_policy_s3_vector_store_access
  }
}