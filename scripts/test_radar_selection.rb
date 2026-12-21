# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"
require "yaml"
require_relative "radar_selection"

class RadarSelectionTest < Minitest::Test
  def coverage(complete: true)
    WatchtowerRadarSelection::DOMAINS.product(WatchtowerRadarSelection::LANES).map do |domain, lane|
      {
        "domain" => domain, "lane" => lane, "sources" => ["#{domain.downcase}-source"],
        "scope" => "Périmètre contrôlé.", "checked_at" => "2026-09-10T10:00:00+02:00",
        "from" => "2026-09-09", "through" => "2026-09-10",
        "result" => complete ? "aucun changement retenu" : "échec", "complete" => complete,
        "note" => complete ? "Intervalle parcouru." : "Source inaccessible."
      }
    end
  end

  def candidate(id, overrides = {})
    {
      "id" => id,
      "identity_key" => "product:#{id}",
      "name" => id.capitalize,
      "canonical_url" => "https://example.org/#{id}",
      "nature" => "outil",
      "novelty" => "Nouveau hors OSS",
      "origin" => "Éditeur Test",
      "subject" => "Changement #{id}",
      "product_version" => "1.0",
      "environment" => "exposition inconnue",
      "substantive_change" => true,
      "architectural_effect" => true,
      "primary_evidence" => true,
      "open_source" => false,
      "new_project" => false,
      "license" => nil,
      "impact_architectural" => 3,
      "urgence" => 2,
      "pertinence_stack" => 3,
      "confiance" => 4,
      "recency" => "48h",
      "coverage_lanes" => [],
      "signal_level" => "normal",
      "scoring_note" => "Notes justifiées.",
      "fact" => "Fait vérifié.",
      "decision" => "qualify",
      "owner" => "plateforme",
      "due_date" => "2026-09-24",
      "evidence" => [{ "source_id" => "source", "url" => "https://example.org/#{id}", "primary" => true, "observed_at" => "2026-09-10", "fact" => "Fait vérifié." }]
    }.merge(overrides)
  end

  def manifest(candidates, complete: true)
    {
      "schema_version" => 2,
      "date" => "2026-09-10",
      "algorithm" => "scan-filter-verify-publish",
      "sources" => {
        "control" => %w[aws-source gcp-source ia-source],
        "discovery" => ["github-trending"],
        "qualification" => []
      },
      "coverage" => coverage(complete: complete),
      "source_failures" => complete ? [] : %w[aws gcp ia].map { |domain|
        { "source_id" => "#{domain}-source", "period" => "2026-09-09/2026-09-10", "consequence" => "Couverture incomplète." }
      },
      "candidate_yield_note" => "Fixture de moins de douze candidats.",
      "candidates" => candidates
    }
  end

  def oss(id, overrides = {})
    candidate(id, {
      "novelty" => "Nouveau projet OSS", "open_source" => true,
      "new_project" => true, "license" => "Apache-2.0"
    }.merge(overrides))
  end

  def test_quiet_cycle_selects_every_eligible_candidate
    data = manifest([candidate("a"), candidate("b"), oss("c")])
    WatchtowerRadarSelection.select!(data)

    assert_equal %w[a b c], data.dig("selection", "selected_ids")
    assert_equal 3, data.dig("selection", "selected_count")
    assert_match(/3 sujet\(s\) éligible\(s\)/, data.dig("selection", "minimum_exception"))
    assert_empty WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10), selected: true)
  end

  def test_critical_candidate_is_first_and_not_evicted_for_quota
    candidates = [candidate("critical", "urgence" => 5)] + (1..5).map { |n| candidate("normal-#{n}") } + [oss("oss-1"), oss("oss-2")]
    data = manifest(candidates)
    WatchtowerRadarSelection.select!(data)

    assert_equal "critical", data.dig("selection", "selected_ids", 0)
    assert data["candidates"].find { |item| item["id"] == "critical" }["mandatory"]
    assert_equal 3, data.dig("selection", "oss_required")
    refute_nil data.dig("selection", "oss_exception")
  end

  def test_quota_replaces_lowest_non_mandatory_candidate
    candidates = (1..5).map { |n| candidate("normal-#{n}", "urgence" => 3) } +
      (1..3).map { |n| oss("oss-#{n}", "urgence" => 1) }
    data = manifest(candidates)
    WatchtowerRadarSelection.select!(data)

    assert_equal 7, data.dig("selection", "selected_count")
    assert_equal 3, data.dig("selection", "oss_selected")
    assert_nil data.dig("selection", "oss_exception")
    assert_nil data.dig("selection", "minimum_exception")
  end

  def test_quota_never_evicts_urgent_or_deprecation_candidates
    candidates = (1..4).map { |n| candidate("urgent-#{n}", "urgence" => 4) } +
      [candidate("deprecation", "urgence" => 2, "coverage_lanes" => ["IA/lifecycle_deprecations"])] +
      (1..3).map { |n| oss("oss-#{n}", "urgence" => 1) }
    data = manifest(candidates)
    WatchtowerRadarSelection.select!(data)

    assert_equal 7, data.dig("selection", "selected_count")
    assert_includes data.dig("selection", "selected_ids"), "deprecation"
    assert_equal 2, data.dig("selection", "oss_selected")
    assert_match(/urgent ou de dépréciation/, data.dig("selection", "oss_exception"))
  end

  def test_prose_is_required_only_for_selected_candidates_in_schema_2
    data = manifest([candidate("a"), candidate("b", "urgence" => 1)] + (1..6).map { |n| candidate("c#{n}", "impact_architectural" => 4) })
    WatchtowerRadarSelection.select!(data)
    errors = WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10), selected: true, prose: true)
    assert errors.any? { |message| message.include?("pitch_court absent") }
    refute errors.any? { |message| message.start_with?("b.") }, errors.inspect

    data["candidates"].select { |item| item["selection_status"] == "selected" }.each_with_index do |item, index|
      item.merge!("pitch_court" => "Court.", "analyse" => "Analyse.", "utilite" => "Utile.", "success_criterion" => "Succès.")
      item["pitch_detaille"] = "Détail." if index < 4
    end
    errors = WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10), selected: true, prose: true)
    assert_equal ["au plus 3 pitchs détaillés"], errors
  end

  def test_legacy_schema_1_still_requires_the_historical_prose_fields
    data = manifest([candidate("a")]).merge("schema_version" => 1)
    errors = WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10))
    assert errors.any? { |message| message.include?("analysis absent") }
  end

  def test_low_confidence_requires_weak_signal_label
    rejected = candidate("rejected", "confiance" => 2)
    accepted = candidate("accepted", "confiance" => 2, "signal_level" => "signal faible")
    data = manifest([rejected, accepted])
    WatchtowerRadarSelection.select!(data)

    assert_equal ["accepted"], data.dig("selection", "selected_ids")
    assert_match(/confiance inférieure/, rejected["selection_reason"])
  end

  def test_managed_novelty_requires_an_exact_origin
    data = manifest([candidate("missing-origin", "origin" => nil)])

    assert WatchtowerRadarSelection.validate(data).any? { |message| message.include?("origin requis") }
  end

  def test_known_identity_must_be_a_substantive_update
    wrong = candidate("wrong", "identity_key" => "known")
    update = candidate("update", "identity_key" => "known-2", "novelty" => "Mise à jour")
    data = manifest([wrong, update])
    WatchtowerRadarSelection.select!(data, identities: { "known" => "SIG-1", "known-2" => "SIG-2" })

    assert_match(/doit être une Mise à jour/, wrong["selection_reason"])
    assert_equal ["update"], data.dig("selection", "selected_ids")
  end

  def test_light_candidate_rejected_by_a_filter_needs_only_identity_and_note
    light = {
      "id" => "light", "identity_key" => "product:light", "name" => "Light",
      "canonical_url" => "https://example.org/light", "novelty" => "Nouveau hors OSS", "origin" => "Éditeur Test",
      "subject" => "Annonce sans conséquence", "substantive_change" => true, "architectural_effect" => false,
      "primary_evidence" => false, "rejection_note" => "Aucune décision d’architecture modifiée."
    }
    data = manifest([candidate("full"), light])
    WatchtowerRadarSelection.select!(data)

    assert_equal ["full"], data.dig("selection", "selected_ids")
    assert_equal "impact architectural non démontré", light["selection_reason"]
    errors = WatchtowerRadarSelection.validate(manifest([light.merge("rejection_note" => nil)]))
    assert_includes errors, "candidates[0].rejection_note absent"
  end

  def test_non_substantive_update_is_rejected
    update = candidate("update", "identity_key" => "known", "novelty" => "Mise à jour", "substantive_change" => false)
    data = manifest([update])
    WatchtowerRadarSelection.select!(data, identities: { "known" => "SIG-1" })

    assert_empty data.dig("selection", "selected_ids")
    assert_equal "changement non substantiel", update["selection_reason"]
  end

  def test_replays_historical_selection_fixtures
    fixture = YAML.safe_load(File.read(File.join(__dir__, "fixtures/radar_selection_cases.yaml")))
    fixture.fetch("cases").each do |scenario|
      candidates = scenario.fetch("candidates").map do |values|
        overrides = values.dup
        id = overrides.delete("id")
        is_oss = overrides.delete("oss")
        is_oss ? oss(id, overrides) : candidate(id, overrides)
      end
      data = manifest(candidates)
      WatchtowerRadarSelection.select!(data)
      assert_equal scenario["expected"], data.dig("selection", "selected_ids"), scenario["name"]
    end
  end

  def test_duplicate_identity_is_rejected_before_selection
    data = manifest([candidate("a", "identity_key" => "same"), candidate("b", "identity_key" => "same")])

    error = assert_raises(WatchtowerRadarSelection::Error) { WatchtowerRadarSelection.select!(data) }
    assert_match(/identity_key candidate dupliquée/, error.message)
  end

  def test_same_release_notes_url_can_carry_distinct_identities
    first = candidate("a", "canonical_url" => "https://example.org/releases")
    second = candidate("b", "canonical_url" => "https://example.org/releases")
    data = manifest([first, second, oss("c")])

    WatchtowerRadarSelection.select!(data)
    assert_equal %w[a b c], data.dig("selection", "selected_ids")
  end

  def test_failed_coverage_is_valid_when_explained
    data = manifest([oss("a")], complete: false)

    assert_empty WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10))
  end

  def test_coverage_results_are_recomputed_from_selected_candidates
    data = manifest([candidate("a", "coverage_lanes" => ["AWS/releases_features"])])
    WatchtowerRadarSelection.select!(data)

    aws_release = data["coverage"].find { |entry| entry["domain"] == "AWS" && entry["lane"] == "releases_features" }
    gcp_release = data["coverage"].find { |entry| entry["domain"] == "GCP" && entry["lane"] == "releases_features" }
    assert_equal "signal retenu", aws_release["result"]
    assert_equal "aucun changement retenu", gcp_release["result"]
  end

  def test_selection_cli_writes_the_locked_manifest
    Dir.mktmpdir("watchtower-selection-cli-") do |dir|
      manifest_path = File.join(dir, "manifest.yaml")
      signals_path = File.join(dir, "signals.yaml")
      File.write(manifest_path, YAML.dump(manifest([oss("a")])))
      File.write(signals_path, YAML.dump({
        "schema_version" => 3, "format" => "tabular-v1",
        "signal_fields" => %w[id identity_key last_seen status], "signals" => []
      }))

      _stdout, stderr, status = Open3.capture3(
        RbConfig.ruby, File.join(__dir__, "select_radar_candidates.rb"),
        "--manifest", manifest_path, "--signals", signals_path
      )
      assert status.success?, stderr
      selected = YAML.safe_load(File.read(manifest_path), permitted_classes: [Date])
      assert_equal ["a"], selected.dig("selection", "selected_ids")
    end
  end

  def test_quota_is_fifty_percent_from_december_2026
    candidates = (1..5).map { |n| candidate("normal-#{n}", "urgence" => 3) } +
      (1..4).map { |n| oss("oss-#{n}", "urgence" => 1) }
    data = manifest(candidates).merge("date" => "2026-12-06")
    data["coverage"].each { |entry| entry.merge!("checked_at" => "2026-12-06", "through" => "2026-12-06") }
    WatchtowerRadarSelection.select!(data)

    assert_equal 7, data.dig("selection", "selected_count")
    assert_equal 4, data.dig("selection", "oss_required")
    assert_equal 4, data.dig("selection", "oss_selected")
    assert_nil data.dig("selection", "oss_exception")
    assert_equal 3, WatchtowerRadarSelection.oss_required(7, Date.new(2026, 12, 5))
    assert_equal 4, WatchtowerRadarSelection.oss_required(7, "2026-12-06")
  end

  def test_only_one_vulnerability_is_selected_from_december_21_2026
    candidates = [
      candidate("cve-critical", "vulnerability" => true, "impact_architectural" => 5, "urgence" => 4),
      candidate("cve-high", "vulnerability" => true, "urgence" => 4),
      candidate("cve-key", "identity_key" => "kubernetes:cve-2026-1:x", "urgence" => 3),
      candidate("feature", "urgence" => 1)
    ]
    data = manifest(candidates).merge("date" => "2026-12-21")
    data["coverage"].each { |entry| entry.merge!("checked_at" => "2026-12-21", "through" => "2026-12-21") }
    WatchtowerRadarSelection.select!(data)

    assert_equal %w[cve-critical feature], data.dig("selection", "selected_ids")
    capped = data["candidates"].select { |item| item["selection_reason"].to_s.start_with?("plafond CVE") }
    assert_equal %w[cve-high cve-key], capped.map { |item| item["id"] }

    earlier = manifest(candidates.map(&:dup))
    WatchtowerRadarSelection.select!(earlier)
    assert_equal 4, earlier.dig("selection", "selected_count")
  end

  def test_several_discovery_sources_are_accepted
    data = manifest([candidate("a")])
    data["sources"]["discovery"] = %w[github-trending trendshift github-new-ai github-new-cloud hn-show cncf-maturity]
    refute_includes WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10)), "au moins une source de découverte est requise"
    data["sources"]["discovery"] = []
    assert_includes WatchtowerRadarSelection.validate(data, date: Date.new(2026, 9, 10)), "au moins une source de découverte est requise"
  end
end
