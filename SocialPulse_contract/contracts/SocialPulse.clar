
;; title: SocialPulse
;; version: 1.0.0
;; summary: Sentiment-driven synthetic aggregating social signals, trending topics, and crowd psychology indicators
;; description: A smart contract that tracks social sentiment, trending topics, and crowd psychology metrics

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-sentiment (err u103))
(define-constant err-invalid-weight (err u104))
(define-constant err-unauthorized (err u105))

;; Sentiment score range: 0-100 (0=very negative, 50=neutral, 100=very positive)
(define-constant min-sentiment u0)
(define-constant max-sentiment u100)

;; Data Variables
(define-data-var next-topic-id uint u0)
(define-data-var next-signal-id uint u0)
(define-data-var oracle-authorized bool true)

;; Data Maps

;; Trending topics with aggregated sentiment
(define-map topics
  { topic-id: uint }
  {
    name: (string-ascii 64),
    total-signals: uint,
    avg-sentiment: uint,
    total-engagement: uint,
    created-at: uint,
    last-updated: uint,
    creator: principal,
    is-active: bool
  }
)

;; Individual social signals
(define-map social-signals
  { signal-id: uint }
  {
    topic-id: uint,
    sentiment-score: uint,
    engagement-weight: uint,
    signal-type: (string-ascii 32),
    timestamp: uint,
    reporter: principal,
    metadata-hash: (optional (buff 32))
  }
)

;; Topic name to ID mapping for quick lookups
(define-map topic-names
  { name: (string-ascii 64) }
  { topic-id: uint }
)

;; Crowd psychology indicators per topic
(define-map psychology-indicators
  { topic-id: uint }
  {
    fear-index: uint,
    greed-index: uint,
    uncertainty-index: uint,
    conviction-index: uint,
    volatility-score: uint,
    last-calculated: uint
  }
)

;; Authorized oracles/reporters
(define-map authorized-reporters
  { reporter: principal }
  { is-authorized: bool, signals-submitted: uint }
)

;; User reputation scores
(define-map user-reputation
  { user: principal }
  { reputation-score: uint, total-signals: uint, accuracy-rate: uint }
)

;; Public Functions

;; Create a new trending topic
(define-public (create-topic (name (string-ascii 64)))
  (let
    (
      (topic-id (var-get next-topic-id))
      (existing-topic (map-get? topic-names { name: name }))
    )
    (asserts! (is-none existing-topic) err-already-exists)

    (map-set topics
      { topic-id: topic-id }
      {
        name: name,
        total-signals: u0,
        avg-sentiment: u50,
        total-engagement: u0,
        created-at: block-height,
        last-updated: block-height,
        creator: tx-sender,
        is-active: true
      }
    )

    (map-set topic-names { name: name } { topic-id: topic-id })

    ;; Initialize psychology indicators
    (map-set psychology-indicators
      { topic-id: topic-id }
      {
        fear-index: u50,
        greed-index: u50,
        uncertainty-index: u50,
        conviction-index: u50,
        volatility-score: u0,
        last-calculated: block-height
      }
    )

    (var-set next-topic-id (+ topic-id u1))
    (ok topic-id)
  )
)

;; Submit a social signal for a topic
(define-public (submit-signal
  (topic-id uint)
  (sentiment-score uint)
  (engagement-weight uint)
  (signal-type (string-ascii 32))
  (metadata-hash (optional (buff 32)))
)
  (let
    (
      (signal-id (var-get next-signal-id))
      (topic (unwrap! (map-get? topics { topic-id: topic-id }) err-not-found))
    )
    ;; Validate inputs
    (asserts! (and (>= sentiment-score min-sentiment) (<= sentiment-score max-sentiment)) err-invalid-sentiment)
    (asserts! (and (> engagement-weight u0) (<= engagement-weight u1000)) err-invalid-weight)
    (asserts! (get is-active topic) err-not-found)

    ;; Record the signal
    (map-set social-signals
      { signal-id: signal-id }
      {
        topic-id: topic-id,
        sentiment-score: sentiment-score,
        engagement-weight: engagement-weight,
        signal-type: signal-type,
        timestamp: block-height,
        reporter: tx-sender,
        metadata-hash: metadata-hash
      }
    )

    ;; Update topic aggregates
    (try! (update-topic-sentiment topic-id sentiment-score engagement-weight))

    ;; Update user reputation
    (update-user-reputation tx-sender)

    (var-set next-signal-id (+ signal-id u1))
    (ok signal-id)
  )
)

;; Update psychology indicators for a topic
(define-public (update-psychology-indicators
  (topic-id uint)
  (fear-index uint)
  (greed-index uint)
  (uncertainty-index uint)
  (conviction-index uint)
  (volatility-score uint)
)
  (let
    (
      (topic (unwrap! (map-get? topics { topic-id: topic-id }) err-not-found))
    )
    ;; Only authorized reporters or contract owner can update
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-reporter tx-sender)) err-unauthorized)

    (ok (map-set psychology-indicators
      { topic-id: topic-id }
      {
        fear-index: fear-index,
        greed-index: greed-index,
        uncertainty-index: uncertainty-index,
        conviction-index: conviction-index,
        volatility-score: volatility-score,
        last-calculated: block-height
      }
    ))
  )
)

;; Authorize a reporter
(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-reporters
      { reporter: reporter }
      { is-authorized: true, signals-submitted: u0 }
    ))
  )
)

;; Revoke reporter authorization
(define-public (revoke-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-reporters
      { reporter: reporter }
      { is-authorized: false, signals-submitted: u0 }
    ))
  )
)

;; Deactivate a topic
(define-public (deactivate-topic (topic-id uint))
  (let
    (
      (topic (unwrap! (map-get? topics { topic-id: topic-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (ok (map-set topics
      { topic-id: topic-id }
      (merge topic { is-active: false, last-updated: block-height })
    ))
  )
)

;; Read-Only Functions

;; Get topic details
(define-read-only (get-topic (topic-id uint))
  (ok (map-get? topics { topic-id: topic-id }))
)

;; Get topic by name
(define-read-only (get-topic-by-name (name (string-ascii 64)))
  (match (map-get? topic-names { name: name })
    topic-info (ok (map-get? topics { topic-id: (get topic-id topic-info) }))
    (ok none)
  )
)

;; Get social signal
(define-read-only (get-signal (signal-id uint))
  (ok (map-get? social-signals { signal-id: signal-id }))
)

;; Get psychology indicators for a topic
(define-read-only (get-psychology-indicators (topic-id uint))
  (ok (map-get? psychology-indicators { topic-id: topic-id }))
)

;; Get user reputation
(define-read-only (get-user-reputation (user principal))
  (ok (map-get? user-reputation { user: user }))
)

;; Check if a reporter is authorized
(define-read-only (is-reporter-authorized (reporter principal))
  (match (map-get? authorized-reporters { reporter: reporter })
    auth-info (ok (get is-authorized auth-info))
    (ok false)
  )
)

;; Get overall sentiment for a topic
(define-read-only (get-topic-sentiment (topic-id uint))
  (match (map-get? topics { topic-id: topic-id })
    topic-info (ok (get avg-sentiment topic-info))
    err-not-found
  )
)

;; Get total number of topics
(define-read-only (get-total-topics)
  (ok (var-get next-topic-id))
)

;; Get total number of signals
(define-read-only (get-total-signals)
  (ok (var-get next-signal-id))
)

;; Get crowd psychology summary for a topic
(define-read-only (get-crowd-psychology-summary (topic-id uint))
  (let
    (
      (topic (unwrap! (map-get? topics { topic-id: topic-id }) err-not-found))
      (psychology (unwrap! (map-get? psychology-indicators { topic-id: topic-id }) err-not-found))
    )
    (ok {
      topic-name: (get name topic),
      avg-sentiment: (get avg-sentiment topic),
      total-signals: (get total-signals topic),
      fear-index: (get fear-index psychology),
      greed-index: (get greed-index psychology),
      uncertainty-index: (get uncertainty-index psychology),
      conviction-index: (get conviction-index psychology),
      volatility-score: (get volatility-score psychology)
    })
  )
)

;; Private Functions

;; Update topic sentiment with weighted average
(define-private (update-topic-sentiment (topic-id uint) (new-sentiment uint) (weight uint))
  (let
    (
      (topic (unwrap! (map-get? topics { topic-id: topic-id }) err-not-found))
      (current-signals (get total-signals topic))
      (current-avg (get avg-sentiment topic))
      (current-engagement (get total-engagement topic))
      (new-total-signals (+ current-signals u1))
      (new-total-engagement (+ current-engagement weight))
      ;; Calculate weighted average: (old_avg * old_weight + new_value * new_weight) / total_weight
      (weighted-sum (+ (* current-avg current-engagement) (* new-sentiment weight)))
      (new-avg (if (> new-total-engagement u0)
                   (/ weighted-sum new-total-engagement)
                   current-avg))
    )
    (ok (map-set topics
      { topic-id: topic-id }
      (merge topic {
        total-signals: new-total-signals,
        avg-sentiment: new-avg,
        total-engagement: new-total-engagement,
        last-updated: block-height
      })
    ))
  )
)

;; Update user reputation
(define-private (update-user-reputation (user principal))
  (let
    (
      (current-rep (default-to
        { reputation-score: u50, total-signals: u0, accuracy-rate: u100 }
        (map-get? user-reputation { user: user })
      ))
      (new-total-signals (+ (get total-signals current-rep) u1))
      ;; Reputation increases with participation
      (new-reputation-score (if (< (get reputation-score current-rep) u100)
                                (+ (get reputation-score current-rep) u1)
                                u100))
    )
    (map-set user-reputation
      { user: user }
      {
        reputation-score: new-reputation-score,
        total-signals: new-total-signals,
        accuracy-rate: (get accuracy-rate current-rep)
      }
    )
  )
)

;; Check if user is authorized reporter
(define-private (is-authorized-reporter (user principal))
  (match (map-get? authorized-reporters { reporter: user })
    auth-info (get is-authorized auth-info)
    false
  )
)
