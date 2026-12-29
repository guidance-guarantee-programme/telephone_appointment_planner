module Genesys
  class Schedule
    def initialize(response, appointment)
      @response = response
      @appointment = appointment
    end

    def published_schedule_uri
      result = published_schedules.find do |schedule|
        weeks = materialise_weeks(schedule)

        weeks.any? { |week_start| week_start.iso8601 == appointment.week_date }
      end

      unless result
        Rails.logger.debug(published_schedules)
        raise PublishedScheduleMissingError, "No published schedule for #{appointment.id} on #{appointment.week_date}"
      end

      result['selfUri']
    end

    private

    def materialise_weeks(schedule)
      start_date = Date.parse(schedule['weekDate'])

      schedule['weekCount'].times.map do |week|
        start_date.advance(weeks: week)
      end
    end

    def published_schedules
      Array(response.parsed.dig('result', 'publishedSchedules'))
    end

    attr_reader :response, :appointment
  end
end
