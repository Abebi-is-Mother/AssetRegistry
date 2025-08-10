;; AssetRegistry: An NFT contract for tracking heavy construction equipment.
;; Each piece of equipment is represented by a unique NFT.
(impl-trait .sip-009-nft-trait.nft-trait)

;; --- Constants and Errors ---
(define-constant ERR-NOT-AUTHORIZED u101)

;; --- Data Storage ---
(define-data-var last-token-id uint u0)
(define-data-var contract-owner principal tx-sender)

(define-non-fungible-token asset-registry-nft uint)

;; --- SIP-009 Trait Implementation ---

;; Get the last token ID.
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get the URI for a specific token. This URI would point to a JSON
;; file with the asset's metadata (model, serial number, maintenance log link).
(define-read-only (get-token-uri (token-id uint))
  (ok (some (get-token-uri-for-id token-id)))
)

;; Get the owner of a specific token.
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? asset-registry-nft token-id))
)

;; Transfer a token to a new owner.
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) (err ERR-NOT-AUTHORIZED))
    (nft-transfer? asset-registry-nft token-id sender recipient)
  )
)

;; --- Minting Function ---

;; Mint a new asset NFT. Only the contract owner can do this.
(define-public (mint (recipient principal) (metadata-uri (string-utf8 256)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR-NOT-AUTHORIZED))
    (let ((new-id (+ (var-get last-token-id) u1)))
      (try! (nft-mint? asset-registry-nft new-id recipient))
      (var-set last-token-id new-id)
      ;; Note: In a real contract, we would store the metadata-uri in a map.
      ;; For this example, we assume it's derivable or stored off-chain.
      (ok new-id)
    )
  )
)

;; Private helper to generate a placeholder URI.
(define-private (get-token-uri-for-id (token-id uint))
  ;; In a real app, this would look up from a map.
  (concat "https://assets.example.com/meta/" (uint-to-ascii token-id))
)