require 'rails_helper'

# rubocop:disable Metrics/BlockLength
RSpec.describe Genesys::Schedule, '#published_schedule_uri' do
  let(:response) do
    double(
      parsed: {
        'result' => {
          'publishedSchedules' => [
            {
              'weekDate' => '2026-01-01',
              'selfUri' => '/nice/1/son',
              'weekCount' => week_count
            }
          ]
        }
      }
    )
  end

  subject { described_class.new(response, appointment) }

  context 'when no match could be found' do
    let(:week_count) { 1 }
    let(:appointment) { double(week_date: '2025-01-01', id: 123) }

    it 'raises an error' do
      expect { subject.published_schedule_uri }.to raise_error(
        Genesys::PublishedScheduleMissingError,
        'No published schedule for 123 on 2025-01-01'
      )
    end
  end

  context 'when the schedule runs a single week' do
    let(:week_count) { 1 }

    context 'when a match is found' do
      let(:appointment) { double(week_date: '2026-01-01', id: 123) }

      it 'returns the `selfUri`' do
        expect(subject.published_schedule_uri).to eq('/nice/1/son')
      end
    end
  end

  context 'when the schedule runs multiple weeks' do
    context 'for 2 weeks' do
      let(:week_count) { 2 }
      let(:appointment) { double(week_date: '2026-01-08', id: 123) }

      it 'correctly matches across both weeks' do
        expect(subject.published_schedule_uri).to eq('/nice/1/son')
      end
    end

    context 'for 3 weeks' do
      let(:week_count) { 3 }
      let(:appointment) { double(week_date: '2026-01-15', id: 123) }

      it 'correctly matches across both weeks' do
        expect(subject.published_schedule_uri).to eq('/nice/1/son')
      end
    end
  end
end
# rubocop:enable Metrics/BlockLength
