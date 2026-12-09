# desk2app notify (GitHub Action)

Send a **push notification to your iPhone** from any GitHub Actions workflow, or **pause a workflow until you approve it with Face ID** on your phone. Uses [desk2app](https://desk2app.com), one iPhone app for the web apps, automations and AI agents you build.

## Setup (2 minutes)

1. Install [desk2app](https://apps.apple.com/app/desk2app/id6843775882) on your iPhone.
2. In the [desk2app dashboard](https://desk2app.digeo.nl/dashboard): **Add a system without a website** → **Create server key** → **Show pairing code**, and scan it with the app.
3. Add the key as repository secret `DESK2APP_API_KEY`.

## Notify when a job fails

```yaml
- uses: desk2app/notify-action@v1
  if: failure()
  with:
    api-key: ${{ secrets.DESK2APP_API_KEY }}
    title: "Deploy failed: ${{ github.repository }}"
    body: "${{ github.ref_name }} · run ${{ github.run_number }}"
```

Tapping the notification opens the workflow run.

## Approve a production deploy with Face ID

```yaml
- uses: desk2app/notify-action@v1
  with:
    api-key: ${{ secrets.DESK2APP_API_KEY }}
    title: "Deploy ${{ github.ref_name }} to production?"
    approval: "true"
    approve-label: Deploy
    reject-label: Stop
    timeout-minutes: 30
- run: ./deploy.sh   # only runs after you tapped Deploy and confirmed with Face ID
```

The step succeeds on approval and fails on rejection or timeout.

## Inputs

| Input | Required | Default | |
|---|---|---|---|
| `api-key` | yes | | desk2app server key |
| `title` | yes | | Notification title |
| `body` | no | | Notification text |
| `link` | no | this run | https URL opened on tap |
| `user-id` | no | everyone | Send to one user only |
| `approval` | no | `false` | Wait for a Face ID decision |
| `approve-label` / `reject-label` | no | Approve / Reject | Button labels |
| `timeout-minutes` | no | `20` | Wait time for a decision |

Outputs: `id`, `decision`.

More: [GitHub Actions guide](https://desk2app.com/integrations/github-actions) · [API quickstart](https://desk2app.com/docs/quickstart) · [MCP server](https://desk2app.com/docs/mcp)

MIT License · Made by [DIGEO](https://digeo.nl), the Netherlands.
