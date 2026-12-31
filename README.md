# desk2app notify (GitHub Action)

Send a **push notification to your phone (iPhone or Android)** from any GitHub Actions workflow, or **pause a workflow until you approve it with Face ID** on your phone. Uses [desk2app](https://desk2app.com), one app for iPhone and Android for the web apps, automations and AI agents you build.

## Setup (2 minutes)

1. Install desk2app on your phone ([iPhone](https://apps.apple.com/app/desk2app/id6843775882) or [Android](https://play.google.com/store/apps/details?id=com.desk2app.app)).
2. In the [desk2app dashboard](https://desk2app.com/dashboard): **Add a system without a website** → **Create server key** → **Show pairing code**, and scan it with the app.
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

## Why a "system without a website"?

A desk2app *system* can notify everyone connected without a `user-id`, and its notifications can open any https link, such as this workflow run. A *portal* (a web app on your own domain) needs a `user-id`, and its links must be paths on that domain. If you use a portal key, set `user-id` and a `link` on your own domain.

## Reliability

- A retried request within the same run attempt never sends twice (a `dedupeKey` per run and step).
- Network errors are retried; a failed status check while waiting doesn't fail the job, it just checks again.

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
| `timeout-minutes` | no | `20` | Wait time for a decision. The request on the phone expires at the same moment, so a late tap can't approve a job that already stopped |

Outputs: `id`, `decision`.

## Questions people ask

- [Approve a GitHub Actions deploy from your phone](https://desk2app.com/answers/github-actions-approve-deploy-from-phone)
- [Phone alert when a cron job fails](https://desk2app.com/answers/cron-job-failure-phone-alert)
- [Phone alerts and approvals for Claude Code and Codex](https://desk2app.com/answers/coding-agent-notify-and-approve-from-phone)

More: [GitHub Actions guide](https://desk2app.com/integrations/github-actions) · [API quickstart](https://desk2app.com/docs/quickstart) · [MCP server](https://desk2app.com/docs/mcp)

MIT License · Made by [DIGEO](https://digeo.nl), the Netherlands.
