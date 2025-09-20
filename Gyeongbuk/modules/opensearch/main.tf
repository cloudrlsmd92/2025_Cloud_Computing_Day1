data "aws_iam_policy_document" "aos" {
  statement {
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions   = ["es:*"]
    resources = ["arn:aws:es:${data.aws_region.caller.name}:${data.aws_caller_identity.caller.account_id}:domain/skills-opensearch/*"]
  }
}

resource "aws_opensearch_domain" "aos" {
  domain_name    = "skills-opensearch"
  engine_version = "OpenSearch_2.19"

  cluster_config {
    instance_type           = "r7g.medium.search"
    instance_count          = 2
    dedicated_master_enabled = true
    dedicated_master_type   = "r7g.medium.search"
    dedicated_master_count  = 3
    zone_awareness_enabled  = true
    zone_awareness_config {
      availability_zone_count = 2 
    }
  }

  ebs_options {
    ebs_enabled  = true
    volume_size  = 10
    volume_type  = "gp3"
  }

  advanced_security_options {
    enabled                        = true
    internal_user_database_enabled = true
    master_user_options {
      master_user_name     = "admin"
      master_user_password = "Skill53##"
    }
  }

  encrypt_at_rest {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  node_to_node_encryption {
    enabled = true
  }

  advanced_options = {
    "rest.action.multi.allow_explicit_index" = "true"
  }

  access_policies = data.aws_iam_policy_document.aos.json

  tags = {
    Name = "skills-opensearch"
  }
}