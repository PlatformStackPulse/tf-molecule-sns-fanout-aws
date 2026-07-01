# Unit tests for tf-molecule-sns-fanout-aws
#
# Plan-only tests using a mocked AWS provider — no real AWS calls are made.
# Run with:         terraform test
# Run verbose:      terraform test -verbose
# Run a single run: terraform test -run "creates_when_enabled"

mock_provider "aws" {}

variables {
  # tf-label context labels
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Molecule inputs
  subscriptions = [
    { protocol = "sqs", endpoint = "arn:aws:sqs:us-east-1:123456789012:eg-test-thing-queue" },
    { protocol = "lambda", endpoint = "arn:aws:lambda:us-east-1:123456789012:function:eg-test-thing-fn" },
  ]

  topic_policy = null
}

# ---------------------------------------------------------------------------
# When enabled, the molecule provisions the SNS topic and exposes its outputs.
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled == true when default enabled input is used"
  }
}

# ---------------------------------------------------------------------------
# When disabled, no topic is created and the topic outputs collapse to null.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled       = false
    subscriptions = []
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled == false when enabled = false"
  }

  assert {
    condition     = output.topic_arn == null
    error_message = "topic_arn output should be null when the module is disabled"
  }
}
