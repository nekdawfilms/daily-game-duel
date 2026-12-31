# Setup

Scores live in `data.json` on the `data` branch. The site reads it for everyone; saving needs a GitHub token.

1. The repo owner opens https://github.com/settings/personal-access-tokens/new
2. Token name `daily-game-duel`. Expiration: past the end of your season, or no expiration.
3. Repository access: **Only select repositories**, and pick `daily-game-duel`.
4. Permissions > Repository permissions > **Contents: Read and write**. Nothing else.
5. Generate, copy the token, and keep it in a password manager.
6. On the site, paste it, choose which player you are, press Unlock. Do the same on the second player's device with the same token.

The second player needs no GitHub account. Share the token privately and never commit it.
Anyone holding it can change any score and the site's code in this one repository. To cut off access, delete the token on GitHub and make a new one.
