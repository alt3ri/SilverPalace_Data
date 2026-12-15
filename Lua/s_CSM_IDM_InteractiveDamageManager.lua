local s_CSM_IDM_InteractiveDamageManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IDM_InteractiveDamageManager:OnConstruct()
end

function s_CSM_IDM_InteractiveDamageManager:OnInitialize()
  self.OnInteractiveDamagedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPostInteractiveDamagedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractiveDamaged, self, self.OnPostInteractiveDamaged)
end

function s_CSM_IDM_InteractiveDamageManager:OnUnInitialize()
  if self.OnInteractiveDamagedDelegate then
    self.OnInteractiveDamagedDelegate:RemoveAll()
    self.OnInteractiveDamagedDelegate = nil
  end
  if nil ~= self.OnPostInteractiveDamagedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnPostInteractiveDamagedEventID)
    self.OnPostInteractiveDamagedEventID = nil
  end
end

function s_CSM_IDM_InteractiveDamageManager:RegisterOnInteractiveDamaged(LuaObject, Callback, ...)
  return self.OnInteractiveDamagedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_IDM_InteractiveDamageManager:UnRegisterOnInteractiveDamaged(InBindID)
  self.OnInteractiveDamagedDelegate:UnRegister(InBindID)
end

function s_CSM_IDM_InteractiveDamageManager:GenerateInteractiveDamageFromLua(InDamageInfo)
  local IDamageManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractiveDamageManager.StaticClass())
  if nil == IDamageManager then
    _SP.Logger.LogWarn(string.format("GenerateInteractiveDamageFromLua: get InteractiveDamageManager failed"))
    return
  end
  local CPPDamageInfo = self:_LuaToCPPDamageInfo(InDamageInfo)
  if nil ~= CPPDamageInfo then
    IDamageManager:GenerateInteractiveDamage(CPPDamageInfo)
  end
end

function s_CSM_IDM_InteractiveDamageManager:OnPostInteractiveDamaged(InDamageInfoID)
  local IDamageManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInteractiveDamageManager.StaticClass())
  if nil == IDamageManager then
    _SP.Logger.LogWarn(string.format("OnPostInteractiveDamaged :get InteractiveDamageManager failed"))
    return
  end
  local bGetSuccess, CPPDamageInfo = IDamageManager:ConsumeCachedDamageInfoByID(InDamageInfoID)
  if bGetSuccess then
    local LuaDamageInfo = self:_CPPToLuaDamageInfo(CPPDamageInfo)
    self.OnInteractiveDamagedDelegate:Broadcast(LuaDamageInfo)
  end
end

function s_CSM_IDM_InteractiveDamageManager:_CPPToLuaDamageInfo(InCPPDamageInfo)
  local LuaDamageInfo = {}
  LuaDamageInfo.RangeType = InCPPDamageInfo.DamageRange.RangeType
  LuaDamageInfo.RangeCenter = _SP.TypeConversion.toLuaVector(InCPPDamageInfo.DamageRange.Center)
  LuaDamageInfo.RangeRotation = _SP.TypeConversion.toLuaRotator(InCPPDamageInfo.DamageRange.Rotation)
  local IDamageManager = UE.UInteractiveDamageManager
  if LuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Sphere then
    LuaDamageInfo.RangeRadius = IDamageManager.GetSphereDamageRadius(InCPPDamageInfo)
  elseif LuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Cylinder then
    LuaDamageInfo.RangeRadius = IDamageManager.GetCylinderDamageRadius(InCPPDamageInfo)
    LuaDamageInfo.RangeHalfHeight = IDamageManager.GetCylinderDamageHalfHeight(InCPPDamageInfo)
  elseif LuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Box then
    local UEHalfExtent = IDamageManager.GetBoxDamageHalfExtend(InCPPDamageInfo)
    LuaDamageInfo.RangeHalfExtent = _SP.TypeConversion.toLuaVector(UEHalfExtent)
  end
  LuaDamageInfo.DamageValueType = InCPPDamageInfo.DamageValueType
  LuaDamageInfo.DamageValue = InCPPDamageInfo.DamageValue
  LuaDamageInfo.DamageSrcType = InCPPDamageInfo.DamageSrcType
  return LuaDamageInfo
end

function s_CSM_IDM_InteractiveDamageManager:_LuaToCPPDamageInfo(InLuaDamageInfo)
  local UECenter = _SP.TypeConversion.toUEVector(InLuaDamageInfo.RangeCenter)
  local UERotation = _SP.TypeConversion.toUERotator(InLuaDamageInfo.RangeRotation)
  local IDamageManager = UE.UInteractiveDamageManager
  local CPPDamageInfo
  if InLuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Sphere then
    CPPDamageInfo = IDamageManager.MakeSphereDamageInfo(UECenter, UERotation, InLuaDamageInfo.RangeRadius)
  elseif InLuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Cylinder then
    CPPDamageInfo = IDamageManager.MakeCylinderDamageInfo(UECenter, UERotation, InLuaDamageInfo.RangeRadius, InLuaDamageInfo.RangeHalfHeight)
  elseif InLuaDamageInfo.RangeType == UE.ESPIDamageRangeType.Box then
    local UEHalfExtent = _SP.TypeConversion.toUEVector(InLuaDamageInfo.RangeHalfExtent)
    CPPDamageInfo = IDamageManager.MakeBoxDamageInfo(UECenter, UERotation, UEHalfExtent)
  end
  if nil ~= CPPDamageInfo then
    CPPDamageInfo.DamageValueType = InLuaDamageInfo.DamageValueType
    CPPDamageInfo.DamageValue = InLuaDamageInfo.DamageValue
    CPPDamageInfo.DamageSrcType = InLuaDamageInfo.DamageSrcType
  end
  return CPPDamageInfo
end

return s_CSM_IDM_InteractiveDamageManager
