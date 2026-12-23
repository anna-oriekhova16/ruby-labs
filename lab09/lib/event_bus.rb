# frozen_string_literal: true

class EventBus
  def initialize
    @subscribers = Hash.new { |h, k| h[k] = [] }
    @filters = Hash.new { |h, k| h[k] = [] }
    @middlewares = []
    @error_handler = nil
    @next_id = 1
    @stats_by_event = Hash.new do |h, k|
      h[k] = { published: 0, succeeded: 0, errors: 0, rejected: 0 }
    end
  end

  def subscribe(event, &block)
    validate_event_name!(event)
    raise ArgumentError, 'Необхідно передати блок обробника події.' unless block

    id = @next_id
    @next_id += 1
    @subscribers[event] << { id: id, handler: block }
    id
  end

  def unsubscribe(event, id)
    validate_event_name!(event)
    list = @subscribers[event]
    before = list.length
    list.reject! { |sub| sub[:id] == id }
    list.length < before
  end

  def use(middleware)
    raise ArgumentError, 'Middleware має відповідати на #call.' unless middleware.respond_to?(:call)

    @middlewares << middleware
    self
  end

  def add_filter(event, predicate)
    validate_event_name!(event)
    raise ArgumentError, 'Фільтр має відповідати на #call.' unless predicate.respond_to?(:call)

    @filters[event] << predicate
    self
  end

  def on_error(&block)
    raise ArgumentError, 'Необхідно передати блок обробника помилок.' unless block

    @error_handler = block
    self
  end

  def publish(event, payload)
    validate_event_name!(event)
    event_stats = @stats_by_event[event]
    event_stats[:published] += 1

    unless passes_filters?(event, payload)
      event_stats[:rejected] += 1
      return false
    end

    dispatched = false
    terminal = proc do |final_payload|
      unless dispatched
        dispatched = true
        notify_subscribers(event, final_payload, event_stats)
      end
    end

    chain = build_middleware_chain(terminal)
    chain.call(payload)

    unless dispatched
      event_stats[:rejected] += 1
      return false
    end

    true
  end

  def stats
    keys = %i[published succeeded errors rejected]
    keys.map do |key|
      [key, @stats_by_event.values.sum { |entry| entry[key] }]
    end.to_h
  end

  def event_stats(event)
    @stats_by_event[event].dup
  end

  private

  def validate_event_name!(event)
    return if (event.is_a?(Symbol) || event.is_a?(String)) && !event.to_s.strip.empty?

    raise ArgumentError, 'Назва події має бути непорожнім рядком або символом.'
  end

  def passes_filters?(event, payload)
    @filters[event].all? { |predicate| predicate.call(payload) }
  end

  def build_middleware_chain(terminal)
    @middlewares.reverse_each.reduce(terminal) do |next_handler, middleware|
      proc { |current_payload| middleware.call(current_payload, next_handler) }
    end
  end

  def notify_subscribers(event, payload, event_stats)
    snapshot = @subscribers[event].dup
    snapshot.each do |sub|
      begin
        sub[:handler].call(payload)
        event_stats[:succeeded] += 1
      rescue StandardError => e
        event_stats[:errors] += 1
        invoke_error_handler(event, e, sub[:id])
      end
    end
  end

  def invoke_error_handler(event, error, subscriber_id)
    return unless @error_handler

    @error_handler.call(event, error, subscriber_id)
  rescue StandardError
    nil
  end
end
