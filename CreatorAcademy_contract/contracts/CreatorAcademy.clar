;; title: CreatorAcademy
;; version: 1.0.0
;; summary: Reward content creators who produce guides for multiple games with verified creator status and exclusive in-game items across titles
;; description: This contract manages creator verification, guide submissions, rewards, and in-game item distribution for content creators

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-verified (err u101))
(define-constant err-already-verified (err u102))
(define-constant err-guide-not-found (err u103))
(define-constant err-insufficient-guides (err u104))
(define-constant err-item-not-found (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-invalid-game (err u107))
(define-constant err-invalid-input (err u108))

;; Minimum guides required for verification
(define-constant min-guides-for-verification u3)

;; data vars
;;
(define-data-var next-guide-id uint u1)
(define-data-var next-item-id uint u1)
(define-data-var total-verified-creators uint u0)

;; data maps
;;

;; Creator profile and verification status
(define-map creators
  principal
  {
    verified: bool,
    total-guides: uint,
    reputation-score: uint,
    joined-at: uint
  }
)

;; Game registry
(define-map games
  uint
  {
    name: (string-ascii 50),
    active: bool,
    total-guides: uint
  }
)

(define-map game-name-to-id (string-ascii 50) uint)
(define-data-var next-game-id uint u1)

;; Guide submissions
(define-map guides
  uint
  {
    creator: principal,
    game-id: uint,
    title: (string-ascii 100),
    content-hash: (string-ascii 64),
    created-at: uint,
    upvotes: uint
  }
)

;; In-game items/rewards
(define-map items
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    game-id: uint,
    min-reputation: uint,
    active: bool
  }
)

;; Track which creators claimed which items
(define-map item-claims
  {item-id: uint, creator: principal}
  {claimed-at: uint}
)

;; Track creator guides by creator
(define-map creator-guide-ids
  {creator: principal, index: uint}
  uint
)

;; public functions
;;

;; Register a new game (owner only)
(define-public (register-game (name (string-ascii 50)))
  (let
    (
      (game-id (var-get next-game-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-input)

    (map-set games game-id {
      name: name,
      active: true,
      total-guides: u0
    })

    (map-set game-name-to-id name game-id)
    (var-set next-game-id (+ game-id u1))
    (ok game-id)
  )
)

;; Submit a guide for a game
(define-public (submit-guide (game-id uint) (title (string-ascii 100)) (content-hash (string-ascii 64)))
  (let
    (
      (guide-id (var-get next-guide-id))
      (creator-data (default-to
        {verified: false, total-guides: u0, reputation-score: u0, joined-at: stacks-block-height}
        (map-get? creators tx-sender)))
      (game-data (unwrap! (map-get? games game-id) err-invalid-game))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len content-hash) u0) err-invalid-input)
    (asserts! (get active game-data) err-invalid-game)

    ;; Create guide
    (map-set guides guide-id {
      creator: tx-sender,
      game-id: game-id,
      title: title,
      content-hash: content-hash,
      created-at: stacks-block-height,
      upvotes: u0
    })

    ;; Update creator data
    (map-set creators tx-sender (merge creator-data {
      total-guides: (+ (get total-guides creator-data) u1)
    }))

    ;; Track guide ID for creator
    (map-set creator-guide-ids
      {creator: tx-sender, index: (get total-guides creator-data)}
      guide-id
    )

    ;; Update game data
    (map-set games game-id (merge game-data {
      total-guides: (+ (get total-guides game-data) u1)
    }))

    (var-set next-guide-id (+ guide-id u1))
    (ok guide-id)
  )
)

;; Upvote a guide
(define-public (upvote-guide (guide-id uint))
  (let
    (
      (guide-data (unwrap! (map-get? guides guide-id) err-guide-not-found))
      (creator (get creator guide-data))
      (creator-data (unwrap! (map-get? creators creator) err-guide-not-found))
    )
    ;; Update guide upvotes
    (map-set guides guide-id (merge guide-data {
      upvotes: (+ (get upvotes guide-data) u1)
    }))

    ;; Increase creator reputation
    (map-set creators creator (merge creator-data {
      reputation-score: (+ (get reputation-score creator-data) u1)
    }))

    (ok true)
  )
)

;; Request verification (automatic if criteria met)
(define-public (request-verification)
  (let
    (
      (creator-data (unwrap! (map-get? creators tx-sender) err-insufficient-guides))
    )
    (asserts! (not (get verified creator-data)) err-already-verified)
    (asserts! (>= (get total-guides creator-data) min-guides-for-verification) err-insufficient-guides)

    ;; Grant verification
    (map-set creators tx-sender (merge creator-data {
      verified: true
    }))

    (var-set total-verified-creators (+ (var-get total-verified-creators) u1))
    (ok true)
  )
)

;; Add an in-game item/reward (owner only)
(define-public (add-item (name (string-ascii 50)) (description (string-ascii 200)) (game-id uint) (min-reputation uint))
  (let
    (
      (item-id (var-get next-item-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (is-some (map-get? games game-id)) err-invalid-game)

    (map-set items item-id {
      name: name,
      description: description,
      game-id: game-id,
      min-reputation: min-reputation,
      active: true
    })

    (var-set next-item-id (+ item-id u1))
    (ok item-id)
  )
)

;; Claim an in-game item
(define-public (claim-item (item-id uint))
  (let
    (
      (item-data (unwrap! (map-get? items item-id) err-item-not-found))
      (creator-data (unwrap! (map-get? creators tx-sender) err-not-verified))
      (claim-key {item-id: item-id, creator: tx-sender})
    )
    (asserts! (get verified creator-data) err-not-verified)
    (asserts! (get active item-data) err-item-not-found)
    (asserts! (>= (get reputation-score creator-data) (get min-reputation item-data)) err-insufficient-guides)
    (asserts! (is-none (map-get? item-claims claim-key)) err-already-claimed)

    ;; Record claim
    (map-set item-claims claim-key {
      claimed-at: stacks-block-height
    })

    (ok true)
  )
)

;; Manually verify a creator (owner only)
(define-public (verify-creator (creator principal))
  (let
    (
      (creator-data (default-to
        {verified: false, total-guides: u0, reputation-score: u0, joined-at: stacks-block-height}
        (map-get? creators creator)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get verified creator-data)) err-already-verified)

    (map-set creators creator (merge creator-data {
      verified: true
    }))

    (var-set total-verified-creators (+ (var-get total-verified-creators) u1))
    (ok true)
  )
)

;; Deactivate an item (owner only)
(define-public (deactivate-item (item-id uint))
  (let
    (
      (item-data (unwrap! (map-get? items item-id) err-item-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set items item-id (merge item-data {
      active: false
    }))

    (ok true)
  )
)

;; read only functions
;;

;; Get creator profile
(define-read-only (get-creator (creator principal))
  (ok (map-get? creators creator))
)

;; Check if creator is verified
(define-read-only (is-verified (creator principal))
  (match (map-get? creators creator)
    creator-data (ok (get verified creator-data))
    (ok false)
  )
)

;; Get guide details
(define-read-only (get-guide (guide-id uint))
  (ok (map-get? guides guide-id))
)

;; Get game details
(define-read-only (get-game (game-id uint))
  (ok (map-get? games game-id))
)

;; Get game ID by name
(define-read-only (get-game-id-by-name (name (string-ascii 50)))
  (ok (map-get? game-name-to-id name))
)

;; Get item details
(define-read-only (get-item (item-id uint))
  (ok (map-get? items item-id))
)

;; Check if item has been claimed by creator
(define-read-only (has-claimed-item (item-id uint) (creator principal))
  (ok (is-some (map-get? item-claims {item-id: item-id, creator: creator})))
)

;; Get total verified creators
(define-read-only (get-total-verified-creators)
  (ok (var-get total-verified-creators))
)

;; Get creator's guide ID by index
(define-read-only (get-creator-guide-id (creator principal) (index uint))
  (ok (map-get? creator-guide-ids {creator: creator, index: index}))
)

;; Get contract stats
(define-read-only (get-contract-stats)
  (ok {
    total-guides: (- (var-get next-guide-id) u1),
    total-items: (- (var-get next-item-id) u1),
    total-games: (- (var-get next-game-id) u1),
    total-verified-creators: (var-get total-verified-creators)
  })
)

;; private functions
;;
