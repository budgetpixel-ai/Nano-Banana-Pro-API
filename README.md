# Nano Banana Pro API

<p align="center"><a href="https://budgetpixel.com/models/nano-banana-pro"><img src="https://cdn.budgetpixel.com/model-landing/nano-banana-pro/hero-og-c49278c7-8bcd-4f05-bb44-473cec0b1d0a.webp" alt="Nano Banana Pro sample output" width="720"></a></p>

**Nano Banana Pro** is Google's Gemini 3 Pro Image model. Call it from your own code with the [BudgetPixel API](https://budgetpixel.com/api). It is built for professional assets: reasoning-heavy prompts, legible text and infographics, precise instruction editing and multi-reference composition from up to 9 images, at 1K, 2K or 4K.

One API key, one credit balance, priced per image from **$0.12**, and failed jobs are never charged.

- **Endpoint:** `POST https://api.budgetpixel.com/v1/images/nano-banana-pro`
- **Reference:** [Nano Banana Pro API docs](https://docs.budgetpixel.com/api-reference/google/generate-image-with-nano-banana-pro)
- **Try it in the browser first:** [Nano Banana Pro on BudgetPixel](https://budgetpixel.com/models/nano-banana-pro)

## What you can do with it

- Text-to-image at 1K, 2K or 4K, in ten aspect ratios.
- Readable text, diagrams and infographics from a plain-language brief.
- Instruction-based editing and multi-reference composition from up to 9 images.
- Up to 4 images per request with `num_images`.

## Pricing

Prices as of December 2026. Live prices are on the [model page](https://budgetpixel.com/models/nano-banana-pro), and `POST /v1/cost` quotes any request exactly before you run it.

| Size | Credits per image | Per image | 100 images |
|---|---|---|---|
| 1K | 120 | $0.12 | $12.00 |
| 2K | 120 | $0.12 | $12.00 |
| 4K | 180 | $0.18 | $18.00 |

1,000 credits = $1 at the credit-pack rate. Every paid plan includes API access and monthly credits, from $10 a month ([plans](https://budgetpixel.com/pricing)). The same price at 1K and 2K.

## Quickstart

1. Create an API key in the [developer console](https://budgetpixel.com/developers). The API is included with every paid plan.
2. Export it:

   ```bash
   export BUDGETPIXEL_API_KEY=bpx_live_...
   ```

3. Start a job. The call returns a job `id` right away; the image is not in this response.

   ```bash
   curl -X POST https://api.budgetpixel.com/v1/images/nano-banana-pro \
     -H "Authorization: Bearer $BUDGETPIXEL_API_KEY" \
     -H "Content-Type: application/json" \
     -d '{
     "prompt": "An infographic poster explaining how a coffee bean becomes espresso in five labeled steps, clean flat illustration, legible text.",
     "size": "2K",
     "aspect_ratio": "3:4"
   }'
   ```

4. Poll the job until `status` is `succeeded`. The result is in the `images` array (each `{ url, position }`).

   ```bash
   JOB_ID=...   # the id from step 3
   curl https://api.budgetpixel.com/v1/images/$JOB_ID -H "Authorization: Bearer $BUDGETPIXEL_API_KEY"
   ```

Status moves through `pending`, `starting`, `processing` and `completing` to `succeeded`, `failed` or `timeout`. Output links are signed URLs valid for at least 6 hours (poll again for fresh ones), and the files are deleted 24 hours after the job was created, so download what you want to keep.

## Python and Node.js

Both scripts quote the price, start the job, wait for it and save the result. Local files passed as inputs are uploaded first through `POST /v1/uploads`.

```bash
pip install -r requirements.txt
python examples/python/generate.py "your prompt" --size 2K

node examples/node/generate.mjs "your prompt"
```

- [`examples/python/generate.py`](examples/python/generate.py): requests, argparse, uploads, polling, download.
- [`examples/node/generate.mjs`](examples/node/generate.mjs): Node.js 18+, no dependencies.
- [`examples/curl/generate.sh`](examples/curl/generate.sh): curl + jq.

## More modes

### Combine reference images

Refer to the inputs by their order in the prompt.

```bash
curl -X POST https://api.budgetpixel.com/v1/images/nano-banana-pro \
  -H "Authorization: Bearer $BUDGETPIXEL_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
  "prompt": "Put the person from the first image in the jacket from the second image, standing in the studio from the third image.",
  "reference_images": [
    "https://your-cdn.example/person.jpg",
    "https://your-cdn.example/jacket.jpg",
    "https://your-cdn.example/studio.jpg"
  ],
  "size": "2K"
}'
```

## Parameters

| Parameter | Type | Default / range | What it does |
|---|---|---|---|
| `prompt` (required) | string |  | Text description of the image to generate. |
| `aspect_ratio` | string | `1:1` / `2:3` / `3:2` / `3:4` / `4:3` / `4:5` / `5:4` / `9:16` / `16:9` / `21:9`; default `"1:1"` | Output aspect ratio. |
| `num_images` | integer | default `1`; 1–4 | Number of images to generate. |
| `reference_images` | array of strings | up to 9 | Optional reference images (up to 9) for image editing and multi-reference composition. |
| `size` | string | `1K` / `2K` / `4K`; default `"2K"` | Output resolution tier. |

The full schema, errors and limits are in the [API reference](https://docs.budgetpixel.com/api-reference/google/generate-image-with-nano-banana-pro).

## Limits and errors

- Jobs are asynchronous: poll `GET /v1/images/{id}` every 5 to 15 seconds.
- `401` means a missing or wrong key, `403` a plan or account restriction, `400` a bad request or a prompt blocked by moderation (not charged).
- `429` always carries `Retry-After` (seconds): the per-minute rate limit, the monthly spend limit you set in the console, or a full queue of running jobs.
- Inputs (`image`, `reference_images` and so on) take a public URL, a data URI, raw base64, or a URL returned by [`POST /v1/uploads`](https://docs.budgetpixel.com/api-reference/uploads/upload-input-media).

## FAQ

**How much does the Nano Banana Pro API cost?**
From $0.12 per image; see the table above. You pay in credits at the same prices as the BudgetPixel web app, and only for jobs that succeed.

**Is there a free tier?**
There is no free API tier: the API comes with every paid plan, from $10 a month. A 1K or 2K image costs 120 credits, about $0.12.

**Can I use Nano Banana Pro from Claude, ChatGPT or Cursor instead of code?**
Yes, through the [BudgetPixel MCP server](https://budgetpixel.com/mcp): connect once and ask for an image in the chat, with the same credits.

**Is there a ComfyUI node?**
Yes: [ComfyUI-BudgetPixel](https://github.com/budgetpixel-ai/comfyui-budgetpixel).

**Which other models can I call with the same key?**
Over 70 image, video, music and sound models. See [the API page](https://budgetpixel.com/api) and [the docs](https://docs.budgetpixel.com/introduction).

## Learn more

- [Nano Banana Pro on BudgetPixel](https://budgetpixel.com/models/nano-banana-pro)
- [Nano Banana Pro API reference](https://docs.budgetpixel.com/api-reference/google/generate-image-with-nano-banana-pro)
- [BudgetPixel API: all models on one key](https://budgetpixel.com/learn/budgetpixel-api)

## License

The example code in this repository is MIT licensed. Nano Banana Pro is a model by Google; this repository shows how to call it through the BudgetPixel API.
