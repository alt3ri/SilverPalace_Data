local SMC_HD_HomeDecoration = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/SMC_HD_HomeDecoration")
local lt_HD_HardDecoration_Instance = {}
lt_HD_HardDecoration_Instance.__index = lt_HD_HardDecoration_Instance

function lt_HD_HardDecoration_Instance:New(ActorManager, MountType, SourceConfigID, ConfigSnapshot)
  return setmetatable({
    ActorManager = ActorManager,
    MountType = MountType,
    SourceConfigID = SourceConfigID,
    ConfigSnapshot = ConfigSnapshot,
    bDestroyed = false
  }, lt_HD_HardDecoration_Instance)
end

function lt_HD_HardDecoration_Instance:SetMaterialScheme(ConfigSnapshot, Dependencies)
  if not self:IsValid() then
    return false
  end
  if nil == ConfigSnapshot then
    return false
  end
  if nil == Dependencies or nil == Dependencies.TypeConversion then
    return false
  end
  local TextureRequests = UE.TArray(UE.FSPHomeDecorationTextureRequest())
  for _, TextureConfig in ipairs(ConfigSnapshot.TextureConfigs) do
    local TextureRequest = UE.FSPHomeDecorationTextureRequest()
    TextureRequest.MaterialSlotName = TextureConfig.MaterialSlotName or ""
    TextureRequest.PhysicID = tonumber(TextureConfig.PhysicID) or 0
    TextureRequest.BaseMapPath = TextureConfig.BaseMap or ""
    TextureRequest.NRMPath = TextureConfig.NRM or ""
    TextureRequests:Add(TextureRequest)
  end
  local ColorConfigs = UE.TArray(UE.FSPHomeDecorationColorConfig())
  for _, ColorConfig in ipairs(ConfigSnapshot.ColorConfigs) do
    local ResolvedConfig = UE.FSPHomeDecorationColorConfig()
    ResolvedConfig.HardDecorationID = self.SourceConfigID
    ResolvedConfig.MaterialSlotName = ColorConfig.MaterialSlotName or ""
    ResolvedConfig.ColorA = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorA)
    ResolvedConfig.ColorB = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorB)
    ResolvedConfig.ChangeColorType = ColorConfig.ChangeColorType
    ColorConfigs:Add(ResolvedConfig)
  end
  self.ConfigSnapshot = ConfigSnapshot
  local ColorSlotNames = {}
  for _, ColorConfig in ipairs(ConfigSnapshot.ColorConfigs) do
    table.insert(ColorSlotNames, string.format("%s|ColorConfigID=%s", tostring(ColorConfig.MaterialSlotName), tostring(ColorConfig.ConfigID)))
  end
  local bAccepted = self.ActorManager:RequestHardDecorationMaterial(self.MountType, self.SourceConfigID, TextureRequests, ColorConfigs, SMC_HD_HomeDecoration.AppearanceLoadTag) == true
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_HardDecoration_Instance=>SetMaterialScheme  HomeDecorationColorSwitch Request, DecorationItemID=%s, MountType=%s, ColorSlotCount=%s, ColorSlots=[%s], Accepted=%s", tostring(ConfigSnapshot.DecorationItemID), tostring(self.MountType), tostring(#ColorSlotNames), table.concat(ColorSlotNames, ", "), tostring(bAccepted)))
  return bAccepted
end

function lt_HD_HardDecoration_Instance:GetSpawnRoute()
  return SMC_HD_HomeDecoration.SpawnRoute.Hard
end

function lt_HD_HardDecoration_Instance:IsValid()
  return not self.bDestroyed and self.ActorManager ~= nil and self.MountType > 0 and self.SourceConfigID > 0 and self.ActorManager:ValidateHardDecorationActor(self.MountType, self.SourceConfigID)
end

function lt_HD_HardDecoration_Instance:ApplyWorldTransform(WorldTransform)
  if not self:IsValid() or nil == WorldTransform then
    return false
  end
  local Actor = self.ActorManager:GetHardDecorationActor(self.MountType)
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  Actor:K2_SetActorTransform(WorldTransform, false, UE.FHitResult(), true)
  return true
end

function lt_HD_HardDecoration_Instance:Destroy()
  if self.bDestroyed then
    return
  end
  self.bDestroyed = true
  self.ActorManager = nil
  self.MountType = 0
  self.SourceConfigID = 0
  self.ConfigSnapshot = nil
end

return lt_HD_HardDecoration_Instance
