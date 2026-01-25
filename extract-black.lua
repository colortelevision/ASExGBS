-- Extract Black Pixels for Aseprite
-- Version: 1.1 (Renamed to fix syntax errors)
-- Description: Moves all black pixels (#000000) from the current cel to a new layer.

local script_title = "Extract Black Pixels"

-- Helper to safely get RGBA values from integer pixel
local function get_rgba_values(pixel_value)
    return {
        r = app.pixelColor.rgbaR(pixel_value),
        g = app.pixelColor.rgbaG(pixel_value),
        b = app.pixelColor.rgbaB(pixel_value),
        a = app.pixelColor.rgbaA(pixel_value)
    }
end

-- Check if color is pure black and fully opaque
-- (Renamed this function to avoid the word "is")
local function check_pure_black(c)
    -- Return true if R, G, B are 0 and Alpha is 255
    return c.r == 0 and c.g == 0 and c.b == 0 and c.a == 255
end

local function main()
    local sprite = app.activeSprite
    if not sprite then
        return app.alert{ title=script_title, text="No sprite open." }
    end

    local cel = app.activeCel
    if not cel then
        return app.alert{ title=script_title, text="No active cel selected." }
    end

    local image = cel.image
    local width = image.width
    local height = image.height

    -- Prepare separate images for non-black (keep) and black (extract)
    local keep_image = Image(width, height, image.colorMode)
    local black_image = Image(width, height, image.colorMode)

    -- Define transparent color
    local transparent_pixel = app.pixelColor.rgba(0, 0, 0, 0)
    
    -- Clear images safely
    if keep_image.clear then keep_image:clear(transparent_pixel) end
    if black_image.clear then black_image:clear(transparent_pixel) end

    local black_count = 0

    -- Iterate over every pixel using X/Y loops (Legacy Safe)
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local pixel_val = image:getPixel(x, y)
            local color_data = get_rgba_values(pixel_val)

            -- If pixel is not invisible
            if color_data.a > 0 then
                -- Check if it matches our black criteria
                if check_pure_black(color_data) then
                    black_image:putPixel(x, y, pixel_val)
                    black_count = black_count + 1
                else
                    keep_image:putPixel(x, y, pixel_val)
                end
            end
        end
    end

    if black_count == 0 then
        return app.alert{ title=script_title, text="No black pixels found." }
    end

    app.transaction(function()
        -- 1. Update the original cel (remove black pixels)
        cel.image = keep_image
        
        -- 2. Create new layer for black pixels
        local new_layer = sprite:newLayer()
        new_layer.name = "Black Pixels"
        
        -- Try to place new layer above original (wrapped in pcall for safety)
        pcall(function() new_layer.stackIndex = cel.layer.stackIndex + 1 end)

        -- 3. Create new cel with the extracted pixels
        local new_cel = sprite:newCel(new_layer, cel.frame)
        new_cel.image = black_image
        
        -- Ensure alignment
        new_cel.position = cel.position
    end)

    app.refresh()
end

main()