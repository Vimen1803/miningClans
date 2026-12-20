-- Local Studio only. No HTTP, asset access, or code execution from the game.
local run=game:GetService("RunService")
if not run:IsStudio() or not run:IsServer() or not run:IsRunning() then return end
local storage=game:GetService("ServerStorage")
local marker=storage:FindFirstChild("MiningClansLocalV1")
if not marker or not marker:IsA("StringValue") or (marker.Value~="Play" and marker.Value~="Check") then return end
local prefix="MiningClansV1"..marker.Value
local http=game:GetService("HttpService")
local bridge=Instance.new("BindableFunction")
bridge.Name="LocalProfiles"
local function read(k)
 local s=plugin:GetSetting(k)
 if s==nil then return "" end
 assert(type(s)=="string" and #s<=1500000 and s:match("^[%da-f]+$"),"Invalid save")
 return (s:gsub("..",function(pair) return string.char(tonumber(pair,16)) end))
end
bridge.OnInvoke=function(id,body)
 if type(id)~="string" or not id:match("^%d+$") or #id>16 then return nil end
 local k=prefix..id
 if body==nil then return read(k) end
 if type(body)~="string" or #body>750000 then return nil end
 local row=http:JSONDecode(body)
 if row.version~=2 or type(row.pets)~="table" or type(row.coins)~="number" or row.lock then return nil end
 local encoded=body:gsub(".",function(c) return string.format("%02x",string.byte(c)) end)
 local old=plugin:GetSetting(k)
 if old~=nil and old~=encoded then plugin:SetSetting(k.."Previous",old) end
 plugin:SetSetting(k,encoded)
 return read(k)==body
end
bridge.Parent=marker
print("MC.LocalBridge ready",marker.Value)
