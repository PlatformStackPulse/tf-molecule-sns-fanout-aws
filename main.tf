# Molecule: SNS Fanout (Topic + Subscriptions + Policy)
module "topic" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-sns-topic-aws.git?ref=v1.1.0"

  context = module.this.context
}

module "topic_policy" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-sns-topic-policy-aws.git?ref=v1.1.0"

  count     = var.topic_policy != null ? 1 : 0
  context   = module.this.context
  topic_arn = module.topic.arn
  policy    = var.topic_policy

  depends_on = [module.topic]
}

module "subscriptions" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-sns-topic-subscription-aws.git?ref=v1.1.0"

  for_each = { for idx, sub in var.subscriptions : idx => sub }

  context   = module.this.context
  topic_arn = module.topic.arn
  protocol  = each.value.protocol
  endpoint  = each.value.endpoint

  depends_on = [module.topic]
}
