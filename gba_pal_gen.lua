local spr = app.activeSprite
if not spr then
  app.alert("No active sprite.")
  return
end

-- Dialog
local dlg = Dialog("Create GBA Palette (Color + Neutrals + Red)")
dlg:radio{ id="pal16", label="Palette size", text="16 colors", selected=true }
dlg:radio{ id="pal256", text="256 colors" }
dlg:button{ id="ok", text="OK", focus=true }
dlg:button{ id="cancel", text="Cancel" }
dlg:show()
if not dlg.data.ok then return end

local COUNT = dlg.data.pal16 and 16 or 256
local newPal = Palette(COUNT)
local idx = 0

local function gba(v) return math.floor(v * 31 + 0.5) * 8 end

-- 0: transparent
newPal:setColor(idx, Color{ r=0, g=0, b=0, a=0 }); idx = idx + 1

-- Grays
local grayCount = dlg.data.pal16 and 4 or 40
for i=0,grayCount-1 do
  local v = i / math.max(1, grayCount-1)
  local g = gba(v)
  if idx >= COUNT then break end
  newPal:setColor(idx, Color{ r=g, g=g, b=g, a=255 })
  idx = idx + 1
end

-- Browns / earth tones
local brownCount = dlg.data.pal16 and 3 or 30
for i=0,brownCount-1 do
  if idx >= COUNT then break end
  local t = i / math.max(1, brownCount-1)
  local r = gba(0.45 + t*0.3)
  local g = gba(0.25 + t*0.2)
  local b = gba(0.10 + t*0.1)
  newPal:setColor(idx, Color{ r=r, g=g, b=b, a=255 })
  idx = idx + 1
end

-- HSV -> RGB
local function hsv_to_rgb(h,s,v)
  local i = math.floor(h*6)
  local f = h*6 - i
  local p = v*(1-s)
  local q = v*(1-f*s)
  local t = v*(1-(1-f)*s)
  i = i % 6
  if i==0 then return v,t,p end
  if i==1 then return q,v,p end
  if i==2 then return p,v,t end
  if i==3 then return p,q,v end
  if i==4 then return t,p,v end
  return v,p,q
end

-- Fill remaining slots with FULL hue coverage (includes red again near 0/1)
local remaining = COUNT - idx
for k=0,remaining-1 do
  local h = k / math.max(1, remaining)      -- 0..(almost 1)
  local s = 0.90
  local v = 0.95
  local r,g,b = hsv_to_rgb(h,s,v)
  newPal:setColor(idx, Color{ r=gba(r), g=gba(g), b=gba(b), a=255 })
  idx = idx + 1
end

app.transaction("Set GBA Palette", function()
  spr:setPalette(newPal)
end)

app.refresh()
app.alert("Done! GBA palette created (includes red + neutrals).")

