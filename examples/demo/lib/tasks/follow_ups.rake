namespace :follow_ups do
  desc "Deliver pending follow-ups once. RETRY_FAILED=1 also retries failed ones."
  task deliver: :environment do
    count = 0
    FollowUpWorker.run(retry_failed: ENV["RETRY_FAILED"] == "1") do |interaction, outcome|
      count += 1
      puts "Follow-up #{interaction.id}: #{outcome}"
    end
    puts "No follow-ups to deliver." if count.zero?
  end
end
