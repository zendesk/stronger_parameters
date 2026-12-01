# NEXT

# v2.25.1
- Remove sensitive data from logs for nested parameters
- Store `action_on_invalid_parameters` override per fiber, not process-wide.
- Permit unpermitted descendants of already-permitted constraint results on Rails main. ([#165](https://github.com/zendesk/stronger_parameters/pull/165))

# v2.25.0
- Add a `sentinel:` option to `Parameters.bigid` to allow a sentinel value outside the normal range. ([#159](https://github.com/zendesk/stronger_parameters/pull/159))
- Set explicit GitHub Actions token permissions for CI and gem publication workflows. ([#160](https://github.com/zendesk/stronger_parameters/pull/160))

# v2.24.0
- Add `Parameters.present` to reject blank values using `present?`. ([#153](https://github.com/zendesk/stronger_parameters/pull/153))
- Add `Parameters.csv` to parse comma separated values using an item constraint. ([#154](https://github.com/zendesk/stronger_parameters/pull/154))
- Add `Parameters.size` to validate array length against a range. ([#154](https://github.com/zendesk/stronger_parameters/pull/154))
- Add `format: :iso8601` and `format: :rfc3339` options to date, time, and datetime constraints. ([#156](https://github.com/zendesk/stronger_parameters/pull/156))
- Allow existing typed values in the `*_iso8601` constraints. ([#156](https://github.com/zendesk/stronger_parameters/pull/156))
- Fix permissions on nested constraint results for compatibility with Rails main. ([#157](https://github.com/zendesk/stronger_parameters/pull/157))
- Optimize constraint iteration and absent parameter handling. ([#157](https://github.com/zendesk/stronger_parameters/pull/157))
- Add support for Ruby 3.4 and 4.0, and Rails 7.2, 8.0, and 8.1. ([#138](https://github.com/zendesk/stronger_parameters/pull/138), [#147](https://github.com/zendesk/stronger_parameters/pull/147), [#149](https://github.com/zendesk/stronger_parameters/pull/149))
- Drop Ruby 2.7, 3.0, 3.1, 3.2 support. ([#136](https://github.com/zendesk/stronger_parameters/pull/136), [#138](https://github.com/zendesk/stronger_parameters/pull/138), [#149](https://github.com/zendesk/stronger_parameters/pull/149))
- Drop Rails 5, 6.0, 6.1, 7.0 support. ([#136](https://github.com/zendesk/stronger_parameters/pull/136), [#138](https://github.com/zendesk/stronger_parameters/pull/138), [#149](https://github.com/zendesk/stronger_parameters/pull/149))

# v2.23.1
- Fix an incompatibility with the Rails main branch.

# v2.23.0
- Drop upper limit on ActionPack, test with Rails main.

# v2.22.0
- rails 7.1 support

# v2.21.0
- use match? instead of =~ in HexConstraint

# 2.20.0
- Adds a ULID constraint type

# 2.19.1
- Error string correction in Datetime constraint
- Adds support for date, date_iso8601, time, and time_iso8601 constraints
- Changes ActiveSupport::Notifications.publish -> ActiveSupport::Notifications.instrument
- CI automations

# 2.17.0
- Support for rails in API-only mode
- Drop ruby 2.5 and 2.6 support
- Add ruby 3.0 and 3.1 support
- Add rails 7.0 support

# v2.16.0
- rails 7 support
- rails 4 removed

# v2.15.0.1
- Yanked

# v2.14.1.1
- Allow boolean string values of any casing (eg "TRUE")

# v2.14.0
- Allow strings of numbers with whitespace (eg " 123")

# v2.13.0
- rails 6.1 support
- drop rails 3 support
- drop ruby 2.4 support

# v2.12.0
- allow parameters to be marked as required (refs GH#72)

# v2.8.0
- Controller support (PermittedParameters)

# v2.7.0
- Add key to error message

# v2.6.0
 - add hex constraint

# v2.5.0
 - rails 5.0 support
 - fix type, null_string => nil_string
 - allow the value "on" to be considered boolean

# v2.4.0
 - support string minimum_size

# v2.3.0
 - decimal constraint

# v2.2.0
 - file type constraint

# v2.1.0
 - encoding fixes

# v2.0.0
 - no longer raises `StrongerParameters::InvalidParameter` inside of constraints: make your custom constraints return `StrongerParameters::InvalidValue` instead
 - added new `Parameters.nil`
 - added new `Parameters.float`
 - added new `Parameters.regexp`
 - added new `Parameters.nil_string`
 - added new unsigned `Parameters.ubigid` and `Parameters.uid`
 - WARNING: no longer accepts `nil` for all parameters, use ` | Parameters.nil`, for transition period you can use this to log all calls that would result in `StrongerParameters::InvalidParameter`, alternatively keep nils and use `ActionController::Parameters.allow_nil_for_everything = true`
 - `action_on_invalid_parameters` will now raise by default
 - `action_on_invalid_parameters` is now set on `ActionController::Parameters`

```Ruby
# tested in test/unit/zendesk/extensions/strong_parameters_test.rb
# remove once we no longer see log messages in production
ActionController::Parameters.action_on_invalid_parameters = lambda do |result, key|
  if result.value.nil? && Rails.env.production?
    Rails.logger.error("Previously allowed nil value passed #{key} -- #{result.message}")
  else
    # default action
    raise StrongerParameters::InvalidParameter.new(result, key)
  end
end
```
