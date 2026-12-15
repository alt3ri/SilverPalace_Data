local s_BW_AnimatorSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_AnimatorSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_BW_AnimatorSystem:OnConstruct:"))
  self.ModuleName = "AnimatorSystem"
end

function s_BW_AnimatorSystem:OnInitialize()
  _SP.Logger.Log(string.format("s_BW_AnimatorSystem:OnInitialize:"))
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
end

function s_BW_AnimatorSystem:OnCoreTick(DeltaTime)
end

function s_BW_AnimatorSystem:OnUnInitialize()
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  self.DynamicScaleChangeEventID = nil
end

function s_BW_AnimatorSystem:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil == PlatformConfig then
    _SP.Logger.LogError(string.format("s_BW_AnimatorSystem:OnDynamicScaleChange: Not found [%d] scale platform config, Use default config ", ScalePlatform))
    return
  end
  local LevelConfig = PlatformConfig[ScaleLevel]
  if nil == LevelConfig then
    _SP.Logger.LogError(string.format("s_BW_AnimatorSystem:OnDynamicScaleChange: Not found [%d] scale level config, Use default config ", ScaleLevel))
    return
  end
  local PerformanceLevel = LevelConfig.AnimPerformanceLevel
  _SP.Logger.Log(string.format("xxing debug s_BW_AnimatorSystem:OnDynamicScaleChange:[%d] [%d] [%d]", ScalePlatform, ScaleLevel, PerformanceLevel))
  local AnimatorSystem = self:GetSPAnimatorSystem()
  if nil == AnimatorSystem then
    _SP.Logger.LogError(string.format("s_BW_AnimatorSystem:OnDynamicScaleChange: AnimatorSystem is nil"))
    return
  end
  AnimatorSystem:SetDynamicScaleParam(ScalePlatform, ScaleLevel, PerformanceLevel)
end

function s_BW_AnimatorSystem:GetSPAnimatorSystem()
  local AnimatorSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAnimatorGameSystem.StaticClass())
  if nil == AnimatorSystem then
    _SP.Logger.LogError(string.format("s_BW_AnimatorSystem:GetSPAnimatorSystem:: AnimatorSystem is nil."))
  end
  return AnimatorSystem
end

return s_BW_AnimatorSystem
