local RegionUtil = {}
local json = require("Util/Json/dkjson")
RegionUtil.RegionOrder = {
  "CN",
  "NA",
  "ASIA",
  "EU",
  "HMT"
}
local validCountryCode = RegionUtil.RegionOrder

function RegionUtil:OnInitialize()
  _SP.Logger.Log("RegionUtil:OnInitialize")
  self.rawUserInfoRegion = nil
  self.defaultRegion = nil
  self.userRegion = nil
  self.sdkUserId = nil
end

function RegionUtil:OnUnInitialize()
  _SP.Logger.Log("RegionUtil:OnUnInitialize")
end

function RegionUtil:GetAvailableRegions(urlMap)
  urlMap = urlMap or _SP.VersionUpdateManager.ClientUrlMap
  local regions = {}
  local isCN = _SP.CPPUtil.IsCNRegion()
  local isInternal = _SP.CPPUtil.IsInternalPackage()
  for _, region in ipairs(self.RegionOrder) do
    if ("CN" == region == isCN or isInternal and "CN" == region) and (nil == urlMap or nil ~= urlMap[region]) then
      table.insert(regions, region)
    end
  end
  return regions
end

function RegionUtil:ResolveUserRegion(inRegion, urlMap)
  local regions = self:GetAvailableRegions(urlMap)
  if _SP.SPUtil.TableContains(regions, inRegion) then
    return inRegion
  end
  if _SP.CPPUtil.IsInternalPackage() and not _SP.CPPUtil.IsCNRegion() and "CN" == regions[1] then
    return regions[2]
  end
  return regions[1]
end

local function GetCacheUserId(sdkUserId)
  if _SP.GEnv.AuthRequired then
    return sdkUserId
  end
  return "OfflineUser"
end

function RegionUtil:GetCacheKey(userId)
  if not userId or "" == userId then
    return nil
  end
  return _SP.CPPUtil.GetPackageType() .. ":" .. userId
end

function RegionUtil:LoadSelectedRegion(userId)
  local key = self:GetCacheKey(userId)
  if not key then
    return nil
  end
  local cache = _SP.LocalCacheManager
  local value = cache:GetLCCommonSetting(1, cache.SystemType.Region, key)
  if value and "" ~= value and self:CheckRegionValid(value) and _SP.SPUtil.TableContains(self:GetAvailableRegions(), value) then
    return value
  end
  return nil
end

function RegionUtil:SetUserRegion(inRegion, sdkUserId)
  local region = self:ResolveUserRegion(inRegion)
  if not region then
    _SP.Logger.LogError("RegionUtil:SetUserRegion no available region, area=" .. tostring(inRegion))
    return false
  end
  self.rawUserInfoRegion = inRegion
  self.defaultRegion = region
  self.sdkUserId = sdkUserId
  local userId = GetCacheUserId(sdkUserId)
  self.userRegion = self:LoadSelectedRegion(userId) or region
  _SP.Logger.Log("RegionUtil:SetUserRegion area=" .. tostring(inRegion) .. ", default=" .. region .. ", selected=" .. self.userRegion)
  return true
end

function RegionUtil:SelectUserRegion(inRegion)
  if not self:CheckRegionValid(inRegion) or not _SP.SPUtil.TableContains(self:GetAvailableRegions(), inRegion) then
    return false
  end
  local userId = GetCacheUserId(self.sdkUserId)
  local key = self:GetCacheKey(userId)
  if not key then
    _SP.Logger.LogWarn("RegionUtil:SelectUserRegion no cache key, region=" .. tostring(inRegion) .. ", userId=" .. tostring(userId))
    return false
  end
  local cache = _SP.LocalCacheManager
  if not cache:SaveCommonSetting(1, cache.SystemType.Region, key, inRegion) then
    _SP.Logger.LogWarn("RegionUtil:SelectUserRegion save cache failed, region=" .. tostring(inRegion) .. ", key=" .. tostring(key))
    return false
  end
  _SP.Logger.Log("RegionUtil:SelectUserRegion " .. tostring(self.userRegion) .. " -> " .. tostring(inRegion) .. ", key=" .. tostring(key))
  self.userRegion = inRegion
  return true
end

function RegionUtil:GetUserRegion()
  if _SP.CPPUtil.IsCNRegion() then
    return "CN"
  end
  if not self.userRegion and not _SP.GEnv.AuthRequired then
    self.userRegion = self:LoadSelectedRegion(GetCacheUserId(self.sdkUserId))
  end
  return self.userRegion or self.defaultRegion or "NA"
end

function RegionUtil:GetRawUserInfoRegion()
  return self.rawUserInfoRegion or ""
end

function RegionUtil:GetHotUpdateRegion()
  if _SP.CPPUtil.IsCNRegion() then
    return "CN"
  end
  local area = self.rawUserInfoRegion
  if ("CN" ~= area or _SP.CPPUtil.IsInternalPackage()) and self:CheckRegionValid(area) then
    return area
  end
  _SP.Logger.LogError("RegionUtil:GetHotUpdateRegion invalid overseas area: " .. tostring(area))
  return nil
end

function RegionUtil:IsOverseaPkg()
  if _SP.CPPUtil.IsCNRegion() then
    return false
  end
  return true
end

function RegionUtil:CheckRegionValid(countryCode)
  if nil == countryCode or "" == countryCode or not _SP.SPUtil.TableContains(validCountryCode, countryCode) then
    _SP.Logger.LogError("RegionUtil:Map2ValidRegion invalid countryCode: " .. tostring(countryCode))
    return false
  end
  return true
end

return RegionUtil
