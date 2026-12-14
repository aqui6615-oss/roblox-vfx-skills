-- Studio authoring probe for one selected reference. Never upload, insert, or execute an asset.
-- Pass strings to preserve exact IDs. A successful fetch still needs visual review.
local market = game:GetService("MarketplaceService")
local content = game:GetService("ContentProvider")

return function(reference, kind)
    assert(kind == "Textures" or kind == "Flipbooks" or kind == "Meshes", "Unknown asset family")
    assert(type(reference) == "string", "Pass an ID string")
    local digits = reference:match("^rbxassetid://(%d+)$") or reference:match("^(%d+)$")
    local n = digits and tonumber(digits)
    assert(n and n > 0 and n <= 9007199254740991, "Invalid or inexact ID")
    local uri = "rbxassetid://" .. digits
    local report = {uri = uri, kind = kind, metadata = "unverified", fetch = "unverified"}
    local ok, info = pcall(function()
        return market:GetProductInfoAsync(n, Enum.InfoType.Asset)
    end)
    if ok and info and info.AssetTypeId then
        report.typeId = info.AssetTypeId
        local expected = if kind == "Meshes" then Enum.AssetType.Mesh else Enum.AssetType.Image
        if info.AssetTypeId ~= expected.Value then
            report.metadata = if info.AssetTypeId == Enum.AssetType.Decal.Value and kind ~= "Meshes"
                then "resolve-linked-image" else "wrong-type"
            return report
        end
        report.metadata = "matched"
    end

    local sample
    if kind == "Meshes" then
        sample = Instance.new("SpecialMesh")
        sample.MeshType = Enum.MeshType.FileMesh
        sample.MeshId = uri
    else
        sample = Instance.new("ImageLabel")
        sample.Image = uri
    end
    local fetched = pcall(function()
        content:PreloadAsync({sample}, function(id, status)
            if id == uri then report.fetch = status.Name end
        end)
    end)
    sample:Destroy()
    if not fetched then report.fetch = "error" end
    return report
end
