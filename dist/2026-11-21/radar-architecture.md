# Radar architecture — 21 novembre 2026
<!-- watchtower:2 -->
> **Tokens utilisés :** `non disponible` — compteur runtime non exposé.

Exposition locale commune : à qualifier. Couverture incomplète : AWS/releases_features, AWS/availability_quotas_costs — aws-whats-new : flux plafonné, période 2026-11-07/2026-11-18 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; AWS/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; GCP/security, IA/security — gcp-security-bulletins : lacune 2026-09-12/2026-10-21 ; GCP/lifecycle_deprecations — gcp-deprecation-policy : lacune 2026-09-12/2026-10-21 ; IA/releases_features, IA/availability_quotas_costs — aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; openai-api-changelog : lacune 2026-09-12/2026-10-21 ; anthropic-release-notes : lacune 2026-09-12/2026-10-21 ; IA/lifecycle_deprecations — aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; openai-api-deprecations : lacune 2026-09-12/2026-10-21 ; anthropic-release-notes : lacune 2026-09-12/2026-10-21. Aucune absence de changement n’en est déduite.

## Vue d’ensemble

| Outil | Type | Pitch rapide | Lien vers la section |
|---|---|---|---|
| [OpenJDK — CVE-2026-114938 (décodeur Base64 AVX-512)](https://docs.cloud.google.com/support/bulletins#gcp-2026-082) | plateforme · OpenJDK | RCE critique dans toute JVM OpenJDK 17.0.6+ sur processeurs AVX-512 VBMI : Elasticsearch, Logstash et les agents Java sont directement concernés. | [Fiche](#openjdk--cve-2026-114938-décodeur-base64-avx-512) |
| [NGINX — CVE-2026-123633 et CVE-2026-123007 (HTTP/2)](https://aws.amazon.com/security/security-bulletins/rss/2026-192-aws/) | outil · F5 NGINX | Failles HTTP/2 de NGINX exploitables à distance sans authentification et invisibles pour AWS WAF : les points d’entrée auto-gérés sont à corriger. | [Fiche](#nginx--cve-2026-123633-et-cve-2026-123007-http2) |
| [GKE — chiffrement applicatif limité aux Secrets (état Spanner)](https://docs.cloud.google.com/kubernetes-engine/docs/release-notes#November_18_2026) | plateforme · GCP | Sur GKE 1.35–1.37 avec état dans Spanner, activer le chiffrement applicatif ne protège que les Secrets, pas tous les objets de l’API. | [Fiche](#gke--chiffrement-applicatif-limité-aux-secrets-état-spanner) |
| [GKE Policy Controller — dépréciation](https://docs.cloud.google.com/release-notes#November_12_2026) | service · GCP | Google déprécie Policy Controller : GKE 1.39 sera inaccessible aux clusters qui l’utilisent, fin de support au 31/12/2027. | [Fiche](#gke-policy-controller--dépréciation) |
| [OpenAI Responses API — fenêtres de complétion en arrière-plan](https://developers.openai.com/api/docs/changelog) | service · OpenAI | OpenAI remplace Flex processing par des fenêtres de complétion de 2 h ou 8 h à −30 % / −40 % sur la Responses API. | [Fiche](#openai-responses-api--fenêtres-de-complétion-en-arrière-plan) |
| [OpenSRE (Tracer-Cloud/opensre)](https://github.com/Tracer-Cloud/opensre) | outil · Nouveau projet OSS | OpenSRE, agent open source auto-hébergé qui diagnostique les échecs CI/CD et propose un correctif sur la PR. | [Fiche](#opensre-tracer-cloudopensre) |
| [Rustrak](https://github.com/rustrak/rustrak) | outil · Nouveau projet OSS | Rustrak, alternative auto-hébergée à Sentry en un conteneur, compatible avec les SDK Sentry et les traces d’agents IA. | [Fiche](#rustrak) |

## [OpenJDK — CVE-2026-114938 (décodeur Base64 AVX-512)](https://docs.cloud.google.com/support/bulletins#gcp-2026-082)

- **Pitch rapide :** **Fait :** GCP-2026-082 (mis à jour le 20/11/2026) et le bulletin 2026-189-AWS (18/11/2026) décrivent CVE-2026-114938, une écriture hors limites exploitable à distance dans le décodeur Base64 d’OpenJDK 17.0.6 et ultérieurs sur x86-64 AVX-512 VBMI ; mitigation immédiate par JDK_JAVA_OPTIONS="-XX:+IgnoreUnrecognizedVMOptions -XX:UseAVX=2", correctifs en 17.0.21.1, 21.0.13.1 et 25.0.5.1. **Analyse :** La vulnérabilité dépend du jeu d’instructions du processeur et non du service, donc le même conteneur peut être exposé sur une famille d’instances et sain sur une autre. Inférence : les JDK embarqués (distribution Elasticsearch, images Logstash, agents APM) ne suivent pas forcément les correctifs de l’OS et doivent être vérifiés séparément.
- **Utilité :** Les runtimes managés GCP (Cloud Run, App Engine, Buildpacks) sont corrigés au 20/11 ; les JVM auto-gérées sur EC2, EKS, GKE ou VM restent à traiter. La mitigation par JDK_JAVA_OPTIONS (UseAVX=2) est immédiate mais réduit les performances des intrinsèques vectoriels et doit être retirée après mise à jour. Restent à qualifier : versions du JDK embarqué dans Elasticsearch/Logstash, familles d’instances (support AVX-512 VBMI) et images de base des services Java. Niveau : normal ; exposition locale : exposition inconnue (JVM auto-gérées, images de conteneurs et types d’instances non inventoriés). **Décision :** qualification par `plateforme observabilité (ELK) et équipes applicatives JVM`, réexamen le 05/12/2026 ; succès = Inventaire des JVM (Elasticsearch, Logstash, agents APM, services Java) avec version JDK et famille d’instance ; chaque JVM affectée est corrigée ou mitigée par JDK_JAVA_OPTIONS avant le 05/12/2026.
- **Repères de comparaison :** Mise à jour JDK 17.0.21.1 / 21.0.13.1 / 25.0.5.1 ; Mitigation JDK_JAVA_OPTIONS -XX:UseAVX=2 ; Images Elastic corrigées par l’éditeur

### Pitch détaillé

Seconde preuve : AWS (2026-189-AWS) confirme la CVE et déploie le correctif sur ses services ; GCP a étendu la liste des produits affectés à Managed Airflow, ce qui montre que des services de données managés embarquent aussi des JVM vulnérables.

## [NGINX — CVE-2026-123633 et CVE-2026-123007 (HTTP/2)](https://aws.amazon.com/security/security-bulletins/rss/2026-192-aws/)

- **Pitch rapide :** **Fait :** Le 18/11/2026, F5 a divulgué CVE-2026-123633 et CVE-2026-123007 dans le module HTTP/2 de NGINX (DoS ou RCE à distance sans authentification) ; AWS (2026-192-AWS) précise que AWS WAF ne peut pas les bloquer et Google (GCP-2026-089) que ses services managés ne sont pas affectés ; correctif en 1.30.7 et 1.31.9. **Analyse :** L’attaque se produit avant la formation d’une requête HTTP complète, ce qui neutralise les défenses applicatives (WAF) et reporte la protection sur la version du binaire ou la désactivation de HTTP/2. Inférence : les contrôleurs d’entrée Kubernetes basés sur NGINX et les sidecars ou reverse proxies embarqués dans des images tierces sont les expositions les plus probables.
- **Utilité :** Les répartiteurs de charge managés (ALB, Cloud Load Balancing, GFE) ne sont pas affectés selon les fournisseurs ; le risque porte sur NGINX auto-géré. Le correctif est une montée en 1.30.7 ou 1.31.9 ; la désactivation de HTTP/2 côté NGINX est un repli temporaire. Restent à qualifier : présence d’un contrôleur d’entrée NGINX sur EKS/GKE, versions d’images, exposition HTTP/2 publique. Niveau : normal ; exposition locale : exposition inconnue (contrôleurs d’entrée, reverse proxies et images NGINX auto-gérés non inventoriés). **Décision :** qualification par `plateforme Kubernetes et réseau`, réexamen le 05/12/2026 ; succès = Liste des déploiements NGINX (contrôleurs d’entrée, proxies, images tierces) avec version ; tous ceux exposés en HTTP/2 sont en 1.30.7/1.31.9 ou ont HTTP/2 désactivé au 05/12/2026.
- **Repères de comparaison :** NGINX 1.30.7 / 1.31.9 ; Désactivation temporaire de HTTP/2 ; Terminaison TLS sur ALB ou Cloud Load Balancing

### Pitch détaillé

Seconde preuve : Google (GCP-2026-087) signale aussi le Router d’Apigee Edge for Private Cloud dans la plage affectée, non exploitable en configuration supportée faute de HTTP/2 ; les produits qui embarquent NGINX doivent donc être vérifiés un par un.

## [GKE — chiffrement applicatif limité aux Secrets (état Spanner)](https://docs.cloud.google.com/kubernetes-engine/docs/release-notes#November_18_2026)

- **Pitch rapide :** **Fait :** Le 18/11/2026, Google a signalé qu’en GKE 1.35 à 1.37, activer le chiffrement applicatif des secrets sur un cluster dont l’état est stocké dans Spanner aboutit à l’état ENCRYPTED (Secrets seuls) au lieu de ALL_OBJECTS_ENCRYPTION_ENABLED, avec rechiffrement manuel requis après rotation de clé Cloud KMS ; un correctif est en cours. **Analyse :** L’écart entre la configuration attendue et l’état réel (ENCRYPTED contre ALL_OBJECTS_ENCRYPTION_ENABLED) fausse une preuve de conformité sans produire d’erreur. Inférence : après une rotation de clé KMS, des Secrets non rechiffrés manuellement restent liés à l’ancienne version de clé, ce qui complique sa désactivation.
- **Utilité :** Les clusters déjà en ALL_OBJECTS_ENCRYPTION_ENABLED ne sont pas touchés ; seuls les clusters configurés récemment sur un plan de contrôle Spanner le sont. Google documente une procédure de vérification et annonce un correctif sans date. Restent à qualifier : clusters GKE concernés, stockage de l’état du plan de contrôle et politique de rotation des clés Cloud KMS. Niveau : normal ; exposition locale : exposition inconnue (versions GKE et état du chiffrement applicatif non inventoriés). **Décision :** qualification par `sécurité plateforme`, réexamen le 05/12/2026 ; succès = État du chiffrement applicatif relevé pour chaque cluster GKE ; les clusters en ENCRYPTED sont identifiés et une procédure de rechiffrement après rotation de clé est documentée au 05/12/2026.

## [GKE Policy Controller — dépréciation](https://docs.cloud.google.com/release-notes#November_12_2026)

- **Pitch rapide :** **Fait :** Le 12/11/2026, Google a déprécié Policy Controller : activation impossible dans de nouveaux projets hôtes de fleet à partir du 31/01/2027, mises à niveau vers GKE 1.39+ bloquées pour les clusters qui l’ont installé, fin du support et des correctifs de sécurité le 31/12/2027. **Analyse :** La dépréciation transforme un choix de policy-as-code managé en dette de version, car elle bloque les mises à niveau GKE au-delà de 1.38. Inférence : la migration la plus directe est un Gatekeeper OPA auto-géré (même moteur sous-jacent) ou la ValidatingAdmissionPolicy native de Kubernetes, à arbitrer selon la couverture des contraintes existantes.
- **Utilité :** L’échéance opérationnelle réelle est la sortie de GKE 1.38 du support, avant le 31/12/2027 ; l’activation dans de nouveaux projets hôtes de fleet sera impossible dès le 31/01/2027. Restent à qualifier : usage de Policy Controller dans les fleets, bibliothèque de contraintes utilisée et dépendance aux tableaux de bord de la console. Niveau : normal ; exposition locale : exposition inconnue (usage de Policy Controller et des fleets GKE non inventorié). **Décision :** qualification par `plateforme Kubernetes`, réexamen le 05/12/2026 ; succès = Inventaire des fleets et clusters utilisant Policy Controller avec la liste de leurs contraintes ; une cible de remplacement est choisie et datée au 05/12/2026.
- **Repères de comparaison :** OPA Gatekeeper auto-géré ; ValidatingAdmissionPolicy (CEL) native ; Kyverno

## [OpenAI Responses API — fenêtres de complétion en arrière-plan](https://developers.openai.com/api/docs/changelog)

- **Pitch rapide :** **Fait :** Le 17/11/2026, OpenAI a ajouté à la Responses API (bêta publique) des fenêtres de complétion en arrière-plan de 2 h et 8 h, facturées 30 % et 40 % sous le tarif Standard ; les nouveaux modèles ne prendront pas en charge Flex processing, qui reste disponible sur les modèles existants pendant la fin de la bêta. **Analyse :** Le traitement IA non interactif à coût réduit passe d’une priorité dégradée (Flex) à un contrat de délai explicite, plus simple à intégrer dans une file asynchrone. Inférence : les pipelines qui dépendent de Flex devront migrer lors du passage aux modèles GPT-6.2, faute de support sur les nouveaux modèles.
- **Utilité :** Utile pour l’enrichissement, la classification ou l’évaluation en masse où le délai est toléré. Limites : bêta publique, fin de Flex sans date publiée, tool calling réservé à la Responses API. Restent à qualifier : usage réel d’OpenAI, de Flex ou de la Batch API, et tolérance de délai des traitements concernés. Niveau : normal ; exposition locale : exposition inconnue (usage d’OpenAI et de Flex non inventorié). **Décision :** surveillance par `architecture IA`, réexamen le 21/12/2026 ; succès = Recensement des usages Flex ou batch OpenAI avec leur tolérance de délai ; décision de migration ou non vers les fenêtres de complétion au 21/12/2026.
- **Repères de comparaison :** OpenAI Batch API ; Inférence batch Amazon Bedrock ; Prédiction batch Vertex AI

## [OpenSRE (Tracer-Cloud/opensre)](https://github.com/Tracer-Cloud/opensre)

- **Pitch rapide :** **Fait :** Le dépôt Tracer-Cloud/opensre (Apache-2.0, environ 13 800 étoiles, release v0.1.2026.11.21 du 21/11/2026, statut alpha publique) fournit un agent Python qui lit un run CI en échec, trace la cause et peut pousser un correctif sur la branche de PR ; intégrations GitHub, GitLab, Jenkins, Kubernetes, ArgoCD, Grafana, Datadog et Sentry ; fournisseur LLM au choix, dont Bedrock et Ollama. **Analyse :** Le pattern « agent de réparation CI » place un composant à privilèges d’écriture dans la chaîne de livraison, ce qui relève de la supply chain autant que de la productivité. Inférence : l’auto-hébergement avec un modèle choisi (Bedrock, Ollama) répond aux contraintes de confidentialité des journaux de build, au prix d’une exploitation propre.
- **Utilité :** Intégrations GitHub, GitLab, Jenkins, Kubernetes et ArgoCD alignées sur la stack déclarée ; aucune intégration native GitHub Actions ni OpenTelemetry n’est listée. Statut alpha publique et API instables : réservé à l’observation. Restent à qualifier : permissions minimales requises sur les dépôts, journalisation des actions de l’agent et coût des appels LLM. Niveau : signal faible ; exposition locale : aucun déploiement local ; CI GitHub/GitLab déclarée. **Décision :** surveillance par `outillage CI/CD`, réexamen le 21/12/2026 ; succès = Revue documentaire des permissions requises et du modèle de déploiement ; décision de suivre ou non au 21/12/2026.
- **Repères de comparaison :** GitLab Duo Agent Platform ; GitHub Copilot coding agent ; AWS DevOps Agent

## [Rustrak](https://github.com/rustrak/rustrak)

- **Pitch rapide :** **Fait :** Le dépôt rustrak/rustrak (AGPL-3.0, environ 1 300 étoiles, release v0.30.1 du 20/11/2026) fournit un suivi d’erreurs, de performances, de logs et de traces d’agents IA compatible avec le protocole Sentry, déployé en un conteneur avec SQLite ou PostgreSQL, et expose une API REST et un point d’accès MCP. **Analyse :** La compatibilité de protocole permet de changer de backend en modifiant seulement le DSN, ce qui rend la réversibilité forte. Inférence : la licence AGPL-3.0 impose une revue juridique si le service est modifié et exposé à des tiers.
- **Utilité :** Pertinent pour des environnements où un Sentry auto-hébergé est trop lourd, ou pour isoler la télémétrie d’erreurs par équipe. Limites : versions 0.x fréquentes avec avertissements de migration, pas d’intégration Kubernetes ni OpenTelemetry native listée, recouvrement partiel avec Elastic APM. Restent à qualifier : besoin réel de suivi d’erreurs hors Elastic APM et contraintes de licence. Niveau : signal faible ; exposition locale : aucun déploiement local. **Décision :** surveillance par `plateforme observabilité`, réexamen le 21/12/2026 ; succès = Comparaison documentée du périmètre Rustrak et Elastic APM pour le suivi d’erreurs ; décision de suivre ou non au 21/12/2026.
- **Repères de comparaison :** Sentry auto-hébergé ; GlitchTip ; Elastic APM (erreurs)

## Sujets écartés

- Hors capacité après classement déterministe (7 sujets publiés) : [Add-on CloudWatch Observability EKS 8.0 — télémétrie OTel/Prometheus et filtrage](https://aws.amazon.com/about-aws/whats-new/2026/11/cloudwatch-eks-addon-custom-telemetry/) ; [Agent Sandbox sur GKE — disponibilité générale](https://github.com/kubernetes-sigs/agent-sandbox) ; [Claude Managed Agents auto-hébergé](https://platform.claude.com/docs/en/release-notes/overview) ; [mcp-gateway-registry — CVE-2026-100307 et CVE-2026-125926](https://aws.amazon.com/security/security-bulletins/rss/2026-179-aws/).
- [Noyau Linux — CVE-2026-99288 (TCP DoS)](https://docs.cloud.google.com/kubernetes-engine/security-bulletins#gcp-2026-088) — impact architectural non démontré : Déni de service sans élévation ni évasion ; l’action (inventaire et correctif des images de nœuds) est déjà portée par le signal différé linux:cve-2026-98432, correctifs 1.37/Ubuntu en cours.
- [Agent Gateway pour GKE (Preview)](https://docs.cloud.google.com/release-notes#November_12_2026) — impact architectural non démontré : Preview limitée au canal Rapid ; même famille que les signaux agent-gateway différés, sans évolution de statut GA ni recommandation nouvelle.
- [Claude Opus 4.8 — retrait du fast mode](https://platform.claude.com/docs/en/release-notes/overview) — impact architectural non démontré : Échéance proche mais changement local à un paramètre d’un modèle, sans contrat d’architecture modifié ni usage déclaré.
- [Route 53 — routage par affinité de zone](https://aws.amazon.com/about-aws/whats-new/2026/11/route-53-affinity-routing/) — impact architectural non démontré : Optimisation de latence et de coût inter-AZ sans lien établi avec la stack déclarée ; à reconsidérer si une topologie EKS multi-AZ est documentée.
- [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) — impact architectural non démontré : Outillage offensif hors périmètre plateforme ; aucune conséquence d’architecture identifiable.
- Exception quota OSS : 2 nouveau(x) projet(s) OSS éligible(s) pour 3 requis ; aucun candidat obligatoire, urgent ou de dépréciation n’a été évincé.
- Rendement : 16 éléments qualifiés sur 184 retenus par mots-clés, 149 titres seuls et 46 dépôts de découverte (deltas du 22/10 au 21/11 pour les pages, du 07/11 au 21/11 pour les flux) : 11 fiches compactes dont 2 nouveaux projets OSS (un par flux de découverte) et 5 rejets notables. Les flux AWS lifecycle EKS et Vertex AI n’ont produit aucun élément ; la période 2026-11-07/2026-11-18 d’aws-whats-new et les lacunes datées des pages restent non parcourues.

## Sources consultées

- `gcp-security-bulletins` — contrôle et qualification — [OpenJDK — CVE-2026-114938 (décodeur Base64 AVX-512)](https://docs.cloud.google.com/support/bulletins#gcp-2026-082) — OpenJDK 17.0.6+, 21.x, 25.x, 27.x ; corrigé en 17.0.21.1, 21.0.13.1, 25.0.5.1 (mises à jour de novembre 2026) ; publié le 2026-11-18 ; effet inconnue ; consulté le 2026-11-21 ; Bulletin GCP-2026-082 : versions affectées, mitigation JDK_JAVA_OPTIONS, runtimes Cloud Run/App Engine/Buildpacks corrigés au 20/11.
- `aws-security-bulletins` — contrôle et qualification — [OpenJDK — CVE-2026-114938 (décodeur Base64 AVX-512)](https://aws.amazon.com/security/security-bulletins/rss/2026-189-aws/) — OpenJDK 17.0.6+, 21.x, 25.x, 27.x ; corrigé en 17.0.21.1, 21.0.13.1, 25.0.5.1 (mises à jour de novembre 2026) ; publié le 2026-11-18 ; effet inconnue ; consulté le 2026-11-21 ; Bulletin 2026-189-AWS : correctif dans les mises à jour OpenJDK de novembre 2026, déploiement en cours sur les services AWS.
- `aws-security-bulletins` — contrôle et qualification — [NGINX — CVE-2026-123633 et CVE-2026-123007 (HTTP/2)](https://aws.amazon.com/security/security-bulletins/rss/2026-192-aws/) — NGINX Open Source 1.9.5–1.31.8 ; corrigé en 1.30.7 (stable) et 1.31.9 (mainline) ; publié le 2026-11-19 ; effet inconnue ; consulté le 2026-11-21 ; Bulletin 2026-192-AWS : six CVE, versions correctives 1.30.7/1.31.9, WAF inefficace au niveau HTTP/2.
- `gcp-security-bulletins` — contrôle et qualification — [NGINX — CVE-2026-123633 et CVE-2026-123007 (HTTP/2)](https://docs.cloud.google.com/support/bulletins#gcp-2026-089) — NGINX Open Source 1.9.5–1.31.8 ; corrigé en 1.30.7 (stable) et 1.31.9 (mainline) ; publié le 2026-11-20 ; effet inconnue ; consulté le 2026-11-21 ; Bulletin GCP-2026-089 : plages affectées, services managés Google non affectés, conseils pour NGINX auto-géré.
- `gke-release-notes` — contrôle et qualification — [GKE — chiffrement applicatif limité aux Secrets (état Spanner)](https://docs.cloud.google.com/kubernetes-engine/docs/release-notes#November_18_2026) — GKE 1.35, 1.36 et 1.37 (plan de contrôle sur Spanner) ; publié le 2026-11-18 ; effet inconnue ; consulté le 2026-11-21 ; Issue GKE : état ENCRYPTED au lieu de ALL_OBJECTS_ENCRYPTION_ENABLED, clusters déjà en ALL_OBJECTS non affectés, correctif en cours.
- `gcp-release-notes` — contrôle et qualification — [GKE Policy Controller — dépréciation](https://docs.cloud.google.com/release-notes#November_12_2026) — Policy Controller (fleet) ; GKE ≤ 1.38 ; publié le 2026-11-12 ; effet 2027-01-31 ; consulté le 2026-11-21 ; Section Policy Controller « Deprecated » : échéances du 31/01/2027 et du 31/12/2027, blocage des mises à niveau 1.39+.
- `openai-api-changelog` — contrôle et qualification — [OpenAI Responses API — fenêtres de complétion en arrière-plan](https://developers.openai.com/api/docs/changelog) — Responses API (bêta publique, 17/11/2026) ; gpt-6.2-astra, gpt-6.2-sol, gpt-6.1-terra, gpt-6-luna ; publié le 2026-11-17 ; effet inconnue ; consulté le 2026-11-21 ; Entrée du 17/11/2026 : fenêtres 2 h/8 h, réductions de 30 %/40 %, Flex non supporté par les nouveaux modèles.
- `github-trending` — découverte et qualification — [OpenSRE (Tracer-Cloud/opensre)](https://github.com/Tracer-Cloud/opensre) — v0.1.2026.11.21 (21/11/2026), alpha publique ; publié le 2026-11-21 ; effet inconnue ; consulté le 2026-11-21 ; Dépôt lu : licence Apache-2.0, alpha publique, modes de déploiement (conteneur, AMI EC2), intégrations et fournisseurs LLM.
- `trendshift` — découverte et qualification — [Rustrak](https://github.com/rustrak/rustrak) — v0.30.1 (20/11/2026) ; publié le 2026-11-20 ; effet inconnue ; consulté le 2026-11-21 ; Dépôt lu : licence AGPL-3.0, image Docker unique, SQLite/PostgreSQL, compatibilité SDK Sentry, release v0.30.1.
- `aws-whats-new`, `aws-bedrock-history`, `aws-eks-lifecycle`, `vertex-ai-release-notes`, `gke-security-bulletins`, `gcp-deprecation-policy`, `anthropic-release-notes`, `openai-api-deprecations` — contrôle — deltas lus dans le cache local le 2026-11-21 via le digest ; candidats retenus ou écartés listés ci-dessus.
- `github-trending` et `trendshift` — découverte — consultés le 2026-11-21.

```watchtower-couverture
algorithm: scan-filter-verify-publish
control_sources:
- aws-whats-new
- aws-bedrock-history
- aws-security-bulletins
- aws-eks-lifecycle
- gcp-release-notes
- gke-release-notes
- vertex-ai-release-notes
- gcp-security-bulletins
- gke-security-bulletins
- gcp-deprecation-policy
- openai-api-changelog
- anthropic-release-notes
- openai-api-deprecations
discovery_sources:
- github-trending
- trendshift
qualification_sources:
- gcp-release-notes
- gke-release-notes
- gcp-security-bulletins
- gke-security-bulletins
- aws-security-bulletins
- aws-whats-new
- anthropic-release-notes
- openai-api-changelog
- github-trending
- trendshift
coverage:
- domain: AWS
  lane: releases_features
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Annonces AWS générales et historique Bedrock ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-11-07/2026-11-18 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-10-21'
- domain: AWS
  lane: security
  sources:
  - aws-security-bulletins
  scope: Bulletins de sécurité AWS (services, SDK, agents, EKS) ; exposition locale inconnue.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-11-07'
  through: '2026-11-21'
  result: signal retenu
  complete: true
  note: Delta 2026-11-07/2026-11-21 collecté par script ; lecture ciblée via le digest.
- domain: AWS
  lane: lifecycle_deprecations
  sources:
  - aws-eks-lifecycle
  - aws-bedrock-history
  scope: Historique documentaire EKS et Bedrock ; inventaire local des versions inconnu.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-21'
- domain: AWS
  lane: availability_quotas_costs
  sources:
  - aws-whats-new
  - aws-bedrock-history
  scope: Régions, quotas et coûts AWS/Bedrock annoncés ; pas d’exposition locale.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-whats-new : flux plafonné, période 2026-11-07/2026-11-18 non couverte ; aws-bedrock-history : lacune 2026-09-07/2026-10-21'
- domain: GCP
  lane: releases_features
  sources:
  - gcp-release-notes
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Notes de version Google Cloud agrégées, GKE et Vertex AI ; disponibilité fournisseur, pas exposition locale.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-11-07'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-11-07/2026-11-21 collecté par script ; lecture ciblée via le digest.
- domain: GCP
  lane: security
  sources:
  - gcp-security-bulletins
  - gke-security-bulletins
  scope: Bulletins de sécurité Google Cloud et GKE ; versions locales inconnues.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-10-21'
- domain: GCP
  lane: lifecycle_deprecations
  sources:
  - gcp-deprecation-policy
  - gke-release-notes
  - vertex-ai-release-notes
  scope: Politique de dépréciation, changements de comportement GKE/Vertex AI et sections Breaking/Deprecated GCP.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'gcp-deprecation-policy : lacune 2026-09-12/2026-10-21'
- domain: GCP
  lane: availability_quotas_costs
  sources:
  - gcp-release-notes
  - vertex-ai-release-notes
  scope: Disponibilités régionales, machines et modèles GCP/Vertex AI ; pas d’exposition locale.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-11-07'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: true
  note: Delta 2026-11-07/2026-11-21 collecté par script ; lecture ciblée via le digest.
- domain: IA
  lane: releases_features
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Changelogs OpenAI, Anthropic, Bedrock et Vertex AI ; disponibilité fournisseur, usage local inconnu.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; openai-api-changelog : lacune 2026-09-12/2026-10-21 ; anthropic-release-notes : lacune 2026-09-12/2026-10-21'
- domain: IA
  lane: security
  sources:
  - aws-security-bulletins
  - gcp-security-bulletins
  scope: Bulletins AWS et GCP touchant SDK, serveurs MCP et agents ; exposition locale inconnue.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'gcp-security-bulletins : lacune 2026-09-12/2026-10-21'
- domain: IA
  lane: lifecycle_deprecations
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-deprecations
  - anthropic-release-notes
  scope: Dépréciations de modèles et de versions d’API OpenAI, Anthropic, Bedrock et Vertex AI.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; openai-api-deprecations : lacune 2026-09-12/2026-10-21 ; anthropic-release-notes : lacune 2026-09-12/2026-10-21'
- domain: IA
  lane: availability_quotas_costs
  sources:
  - aws-bedrock-history
  - vertex-ai-release-notes
  - openai-api-changelog
  - anthropic-release-notes
  scope: Canaux d’accès, régions, quotas et coûts des API IA.
  checked_at: '2026-11-21T10:50:00+01:00'
  from: '2026-10-22'
  through: '2026-11-21'
  result: aucun changement retenu
  complete: false
  note: 'aws-bedrock-history : lacune 2026-09-07/2026-10-21 ; openai-api-changelog : lacune 2026-09-12/2026-10-21 ; anthropic-release-notes : lacune 2026-09-12/2026-10-21'
```

## Sources en échec

- `github-trending` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `trendshift` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `aws-whats-new` — `2026-11-07/2026-11-18` — Flux plafonné à 100 éléments : période antérieure à l’élément le plus ancien non parcourue ; aucune absence de changement n’est déduite.
- `aws-bedrock-history` — `2026-09-07/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-security-bulletins` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `gcp-deprecation-policy` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-changelog` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `openai-api-deprecations` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
- `anthropic-release-notes` — `2026-09-12/2026-10-21` — Interruption de plus de trente jours : période antérieure à la fenêtre non parcourue ; aucune absence de changement n’est déduite.
