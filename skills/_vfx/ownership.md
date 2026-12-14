# Reuse existing IDs and upload original images once

## Existing assets

Treat every entry in the catalog, external reference, preview, user-supplied ID and existing Studio binding as **reuse only**. Reuse even an original image when it already has a suitable Roblox Image ID. Record the selected ID and its role. Do not upload another copy. Tint, resize and time it through Studio properties where permitted. Downloading, recoloring or passing someone else's art through an AI tool does not make it original.

For image properties use the actual **Image** ID. For string texture properties use `rbxassetid://<imageId>`. For Content properties use the appropriate content constructor. If given a Decal ID, resolve its linked Image via the authorized Studio binding or Creator tools and verify it. Do not guess by adding or subtracting numbers. Use a Mesh ID only with a mesh property. A thumbnail URL, local file path, MCP temporary image URI or operation ID cannot stand in for an asset ID.

If a third-party image lacks a usable Roblox ID, request its existing ID or choose a permitted substitute. If a supplied ID is inaccessible or moderated, report that limitation, use another suitable ID or propose a genuinely original design. Never re-upload to bypass a restriction. Do not change sharing permissions automatically.

## New original artwork

For a requested AI image, use an available image generator to make new artwork for the defined visual task. When multiple colors share the same shape, generate a single neutral mask with transparent surroundings. Review it against both dark and light backgrounds. Reuse its single Image ID with different Studio tints, keeping the original edge contrast. Never upload a separate copy per color.

For a **new** image made for the project, including original AI-generated artwork or a user-owned unpublished image authorized for upload, upload it under the intended creator, obtain the resulting Image ID, test it and bind that ID. If provenance is unclear, ask who owns it before uploading. If the user already authorized this particular upload and destination, proceed within that scope. Otherwise ask once with the files, owner, destination and any cost. A request to design an effect alone does not authorize permanent publication.

1. Verify the source, alpha edges, dimensions, intended role, signed-in creator or group and target experience. Check existing project bindings first. Use a private receipt directory shared by the aura and ability skills for this project, outside skill installation folders. Check the image bytes by owner and SHA-256 with [image_receipt.py](scripts/image_receipt.py). It is an offline log. It never sends files.
2. A `ready` receipt supplies a candidate URI to recheck for this experience. For `pending`, resume the existing operation. For `reserved`, inspect prior requests and creator inventory before any further action. A lost response can mean the upload succeeded. An `unknown` receipt does not establish ownership.
3. With authorization and no existing match, reserve once using `--reserve original` or `--reserve ai` immediately before the upload. Keep the file unchanged through completion. An existing reservation blocks duplicate submissions from another skill.
4. Use the available Studio asset upload workflow. With Studio MCP, select the authorized place, inspect current `rbx-permissions` and `rbx-open-cloud-usage` guidance and check the [Assets API](https://create.roblox.com/docs/cloud/guides/usage-assets). Use `open_cloud_invoke` with `POST /assets/v1/assets`, `asset:write`, an approved local `fileContent` file, and the multipart `request` object containing `assetType = "Image"`, name, description and `creationContext.creator` for the actual user or group. Never embed account credentials. Respect approved directories and granted scopes.
5. Record the returned `operations/...` path immediately with `--operation`. Poll that operation with `GET /assets/v1/operations/{operationId}` and `asset:read` at increasing intervals for a bounded time. On timeout retain the pending state. On failure or rejection stop and explain. Reconcile a definitively failed operation before archiving its local receipt for a new authorized attempt. Never blindly repeat POST.
6. Confirm completion, absence of errors, intended owner, moderation outcome, asset type, final Image ID, target permissions and rendering. Then record `--verified` and bind that ID in the effect. Keep a provisional procedural layer if blocked. Report the pending step explicitly. Do not publish the game as part of this workflow.

Example receipt transitions use placeholders. Run each at its corresponding step rather than as a batch.

```sh
python scripts/image_receipt.py RECEIPTS group-123 ART.png
python scripts/image_receipt.py RECEIPTS group-123 ART.png --reserve ai
python scripts/image_receipt.py RECEIPTS group-123 ART.png --operation operations/OPERATION_ID
python scripts/image_receipt.py RECEIPTS group-123 ART.png --verified IMAGE_ID
```

The last command records a verified result provided by the operator. The log cannot authenticate ownership or test access. Keep runtime IDs separate from these local records. See [Roblox asset privacy](https://create.roblox.com/docs/projects/assets/privacy).
