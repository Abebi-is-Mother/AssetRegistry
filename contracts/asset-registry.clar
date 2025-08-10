;; AssetRegistry: An NFT contract for tracking heavy construction equipment.
;; Each piece of equipment is represented by a unique NFT.

;; --- Constants and Errors ---
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-TOKEN-NOT-FOUND (err u102))
(define-constant ERR-INVALID-RECIPIENT (err u103))
(define-constant ERR-INVALID-METADATA (err u104))
(define-constant CONTRACT-OWNER tx-sender)

;; --- Data Storage ---
(define-data-var last-token-id uint u0)
(define-non-fungible-token asset-registry-nft uint)

;; Map to store token URIs
(define-map token-uris uint (string-utf8 256))

;; --- SIP-009 Compatible Functions ---

;; Get the last token ID.
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get the URI for a specific token.
(define-read-only (get-token-uri (token-id uint))
  (ok (map-get? token-uris token-id))
)

;; Get the owner of a specific token.
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? asset-registry-nft token-id))
)

;; Transfer a token to a new owner.
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq sender recipient)) ERR-INVALID-RECIPIENT)
    (asserts! (> token-id u0) ERR-TOKEN-NOT-FOUND)
    (asserts! (<= token-id (var-get last-token-id)) ERR-TOKEN-NOT-FOUND)
    (asserts! (is-some (nft-get-owner? asset-registry-nft token-id)) ERR-TOKEN-NOT-FOUND)
    (try! (nft-transfer? asset-registry-nft token-id sender recipient))
    (ok true)
  )
)

;; --- Minting Function ---

;; Mint a new asset NFT. Only the contract owner can do this.
(define-public (mint (recipient principal) (metadata-uri (string-utf8 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq recipient tx-sender)) ERR-INVALID-RECIPIENT)
    (asserts! (> (len metadata-uri) u0) ERR-INVALID-METADATA)
    (let ((new-id (+ (var-get last-token-id) u1)))
      (try! (nft-mint? asset-registry-nft new-id recipient))
      (map-set token-uris new-id metadata-uri)
      (var-set last-token-id new-id)
      (ok new-id)
    )
  )
)

;; --- Additional Helper Functions ---

;; Get total supply of tokens
(define-read-only (get-total-supply)
  (ok (var-get last-token-id))
)

;; Check if a token exists
(define-read-only (token-exists (token-id uint))
  (is-some (nft-get-owner? asset-registry-nft token-id))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)

;; Burn a token (only owner can burn)
(define-public (burn (token-id uint))
  (begin
    (asserts! (> token-id u0) ERR-TOKEN-NOT-FOUND)
    (asserts! (<= token-id (var-get last-token-id)) ERR-TOKEN-NOT-FOUND)
    (asserts! (is-eq (some tx-sender) (nft-get-owner? asset-registry-nft token-id)) ERR-NOT-AUTHORIZED)
    (try! (nft-burn? asset-registry-nft token-id tx-sender))
    (map-delete token-uris token-id)
    (ok true)
  )
)