require "csv"

namespace :export do
  desc "Export blank CSV for new authority"
  task "blank_csv", %i[tier_name] => :environment do |_, args|
    abort "Tier name must be one of: district, county, unitary" unless %w[district county unitary].include?(args.tier_name)

    CSV.open("blank_file_#{args.tier_name}.csv", "wb") do |csv|
      csv << ["Authority Name", "GSS", "Description", "LGSL", "LGIL", "URL", "Title", "Supported by GOV.UK", "Status", "New URL", "New Title"]
      Service.enabled.each do |service|
        next unless service.tiers.include?(args.tier_name)

        service.interactions.each do |interaction|
          description = "#{service.label}: #{interaction.label}"
          csv << ["<authority name here>", "<authority gss here>", description, service.lgsl_code, interaction.lgil_code, "", "", "TRUE", "missing", "<url for service here>", ""]
        end
      end
    end
  end

  desc "Export blank CSV for new service"
  task "blank_csv_for_service", %i[lgsl lgil] => :environment do |_, args|
    service = Service.where(lgsl_code: args.lgsl).first
    abort "Can't find service LGSL #{args.lgsl}" unless service

    interaction = Interaction.where(lgil_code: args.lgil).first
    abort "Can't find interaction LGIL #{args.lgil}" unless interaction

    tier_ids = service.service_tiers.collect(&:tier_id)

    CSV.open("blank_file_#{args.lgsl}.csv", "wb") do |csv|
      csv << ["Authority Name", "GSS", "Description", "LGSL", "LGIL", "URL", "Title", "Supported by GOV.UK", "Status", "New URL", "New Title"]

      LocalAuthority.active.where(tier_id: tier_ids).find_each do |local_authority|
        description = "#{service.label}: #{interaction.label}"
        csv << [local_authority.name, local_authority.gss, description, service.lgsl_code, interaction.lgil_code, "", "", "TRUE", "missing", "<url for service here>", ""]
      end
    end
  end
end
