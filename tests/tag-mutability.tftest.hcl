mock_provider "aws" {
  alias = "project"
}
variables {
  client      = "ejemplo"
  project     = "pedidos"
  environment = "dev"
}
run "immutable_by_default_has_no_filters" {
  command = plan
  variables {
    ecr_config = { api = { image_tag_mutability = "IMMUTABLE" } }
  }
  assert {
    condition     = aws_ecr_repository.this["api"].image_tag_mutability == "IMMUTABLE" && length(aws_ecr_repository.this["api"].image_tag_mutability_exclusion_filter) == 0
    error_message = "Sin filtros el repositorio es inmutable y no lleva excepciones, como antes."
  }
}
run "immutable_with_latest_excluded" {
  command = plan
  variables {
    ecr_config = {
      api = {
        image_tag_mutability                   = "IMMUTABLE_WITH_EXCLUSION"
        image_tag_mutability_exclusion_filters = [{ filter = "latest" }]
      }
    }
  }
  assert {
    condition     = aws_ecr_repository.this["api"].image_tag_mutability == "IMMUTABLE_WITH_EXCLUSION" && one(aws_ecr_repository.this["api"].image_tag_mutability_exclusion_filter).filter == "latest" && one(aws_ecr_repository.this["api"].image_tag_mutability_exclusion_filter).filter_type == "WILDCARD"
    error_message = "latest queda como excepcion de un repositorio inmutable."
  }
}
run "rejects_filters_without_exclusion_mode" {
  command = plan
  variables {
    ecr_config = {
      api = {
        image_tag_mutability                   = "IMMUTABLE"
        image_tag_mutability_exclusion_filters = [{ filter = "latest" }]
      }
    }
  }
  expect_failures = [var.ecr_config]
}
run "rejects_exclusion_mode_without_filters" {
  command = plan
  variables {
    ecr_config = { api = { image_tag_mutability = "IMMUTABLE_WITH_EXCLUSION" } }
  }
  expect_failures = [var.ecr_config]
}
