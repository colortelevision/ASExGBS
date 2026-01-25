-- Background Tilemap Optimizer for Aseprite
-- Version: 1.0 (Fixed)
-- Description: Counts unique 8x8 tiles. Flipped versions (H/V) share the same slot (GB Studio behavior).

local script_name = "GB Tile Counter"

-- Helper to generate a unique string signature for an 8x8 block
-- Supports generating signatures for flipped versions on the fly
local function get_tile_signature(img, start_x, start_y, flip_x, flip_y)
    local sig = ""
    for y = 0, 7 do
        for x = 0, 7 do
            -- Determine which pixel to read based on flip settings
            local read_x = start_x + (flip_x and (7 - x) or x)
            local read_y = start_y + (flip_y and (7 - y) or y)
            
            -- Bounds check (safe for odd-sized sprites)
            if read_x < img.width and read_y < img.height then
                local pixel = img:getPixel(read_x, read_y)
                sig = sig .. pixel .. ","
            else
                sig = sig .. "x," -- 'x' for out of bounds
            end
        end
    end
    return sig
end

local function main()
    local sprite = app.activeSprite
    if not sprite then return app.alert("There is no active sprite") end
    
    local cel = app.activeCel
    if not cel then return app.alert("No active cel selected") end
    
    local img = cel.image
    
    -- GB Studio Constraints
    local MAX_TILES = 384 -- Standard GB limit (128/256 depending on mode, GB Studio uses dynamic allocation)
    
    local unique_tile_count = 0
    local seen_signatures = {}
    
    -- Iterate through the image in 8x8 chunks
    for y = 0, img.height - 8, 8 do
        for x = 0, img.width - 8, 8 do
            
            -- Get the signature for the tile as it appears normally
            local normal_sig = get_tile_signature(img, x, y, false, false)
            
            -- If we haven't seen this tile (or any of its flipped versions) yet:
            if not seen_signatures[normal_sig] then
                unique_tile_count = unique_tile_count + 1
                
                -- Mark this tile AND all its flipped variants as "seen"
                -- This ensures that a flipped copy later on won't count as a new tile.
                
                -- 1. Normal
                seen_signatures[normal_sig] = true
                
                -- 2. Horizontal Flip
                local h_sig = get_tile_signature(img, x, y, true, false)
                seen_signatures[h_sig] = true
                
                -- 3. Vertical Flip
                local v_sig = get_tile_signature(img, x, y, false, true)
                seen_signatures[v_sig] = true
                
                -- 4. Both Flip
                local hv_sig = get_tile_signature(img, x, y, true, true)
                seen_signatures[hv_sig] = true
            end
        end
    end
    
    app.alert{ 
        title = script_name, 
        text = "Unique Tiles: " .. unique_tile_count .. " / " .. MAX_TILES 
    }
end

main()