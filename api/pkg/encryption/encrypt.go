package encryption

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"io"

	"devlog.com/internal/config"
	"github.com/rs/zerolog/log"
)

type CryptoGraphyHub struct {
	cfg *config.AppConfig
}

func NewCryptoGraphyHub(cfg *config.AppConfig) *CryptoGraphyHub {
	return &CryptoGraphyHub{cfg: cfg}
}

func (c *CryptoGraphyHub) EncryptOauth(oauthToken string) string {
	key, _ := hex.DecodeString(c.cfg.TokenEncryptKey)
	encrypted, err := c.encrypt(oauthToken, key)
	if err != nil {
		log.Err(err)
		return ""
	}
	return encrypted
}


func (c *CryptoGraphyHub) encrypt(plaintext string, key []byte) (string, error) {
	block, err := aes.NewCipher(key)
	if err != nil {
		log.Err(err)
		return "", err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		log.Err(err)
		return "", err
	}
	nonce := make([]byte, gcm.NonceSize())
	if _, err := io.ReadFull(rand.Reader, nonce); err != nil {
		log.Err(err)
		return "", err
	}
	cipherText := gcm.Seal(nonce, nonce, []byte(plaintext), nil)
	return base64.StdEncoding.EncodeToString(cipherText), nil
}

func (c *CryptoGraphyHub) decrypt(encoded string, key []byte) (string, error) {
	data, err := base64.StdEncoding.DecodeString(encoded)
	if err != nil {
		return "", err
	}

	block, err := aes.NewCipher(key)
	if err != nil {
		return "", err
	}

	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return "", err
	}

	if len(data) < gcm.NonceSize() {
		return "", errors.New("ciphertext too short")
	}

	nonce, ciphertext := data[:gcm.NonceSize()], data[gcm.NonceSize():]
	plaintext, err := gcm.Open(nil, nonce, ciphertext, nil)
	if err != nil {
		return "", err
	}

	return string(plaintext), nil
}
