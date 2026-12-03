# frozen_string_literal: true

# @summary Computes the resource title prefix for a given PostgreSQL server instance.
#
# The 'main' instance is never prefixed, keeping its resource titles identical
# to the single-instance behavior. For other instances, the prefix is driven by
# the `$instance_title_prefix` parameter of the `postgresql::globals` class:
# * `true` (default) - the automatic prefix `"<instance>|"`.
# * `false` - no prefix at all.
# * A hash of instance name to prefix - the given prefix for listed instances,
#   the automatic prefix for the others.
#
# @example
#   postgresql::instance_title_prefix('main')  # ''
#   postgresql::instance_title_prefix('inst1') # 'inst1|' (default)
Puppet::Functions.create_function(:'postgresql::instance_title_prefix') do
  # @param instance
  #   The name of the server instance.
  #
  # @return [String]
  #   The prefix to prepend to the resource titles of the instance.
  dispatch :default_impl do
    param 'String[1]', :instance
    return_type 'String'
  end

  def default_impl(instance)
    return '' if instance == 'main'

    call_function('include', 'postgresql::params')
    config = closure_scope['postgresql::params::instance_title_prefix']

    return '' if config == false
    return config[instance] if config.is_a?(Hash) && config.key?(instance)

    "#{instance}|"
  end
end
