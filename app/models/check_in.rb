class CheckIn < ApplicationRecord
  FEELINGS = {
    "great"   => "Went well",
    "okay"    => "Okay",
    "hard"    => "Hard going",
    "skipped" => "Skipped it"
  }.freeze

  belongs_to :plan

  validates :feeling, inclusion: { in: FEELINGS.keys }
  validates :minutes, numericality: { only_integer: true, in: 0..600 }, allow_nil: true
  validates :note, length: { maximum: 1000 }

  def feeling_label = FEELINGS[feeling]
end
