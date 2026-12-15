local SM_Common_IntelMonsterExpose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_IntelMonsterExpose.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelMonsterExpose/SMC_Common_IntelMonsterExpose"):New()
SM_Common_IntelMonsterExpose.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelMonsterExpose/SL_Common_IntelMonsterExpose"):New()

function SM_Common_IntelMonsterExpose:OnConstruct(MainModuleConfig)
  self.IntelMonsterExposeSystem = self:GetIntelMonsterExposeSystem()
end

function SM_Common_IntelMonsterExpose:OnInitialize(MainModuleConfig)
end

function SM_Common_IntelMonsterExpose:OnUnInitialize()
  self.IntelMonsterExposeSystem = nil
end

function SM_Common_IntelMonsterExpose:GetIntelMonsterExposeSystem()
  return self:GetSubModuleSystem("IntelMonsterExposeSystem")
end

function SM_Common_IntelMonsterExpose:TryOpenNearestTrack()
  return self:GetIntelMonsterExposeSystem():TryOpenNearestTrack()
end

function SM_Common_IntelMonsterExpose:GetManualRowList()
  return self:GetIntelMonsterExposeSystem():GetManualRowList()
end

function SM_Common_IntelMonsterExpose:GetManualName(ManualID)
  return self:GetIntelMonsterExposeSystem():GetManualName(ManualID)
end

function SM_Common_IntelMonsterExpose:GetManualInfo(ManualID)
  return self:GetIntelMonsterExposeSystem():GetManualInfo(ManualID)
end

function SM_Common_IntelMonsterExpose:IsManualRowCompleted(ManualID)
  return self:GetIntelMonsterExposeSystem():IsManualRowCompleted(ManualID)
end

function SM_Common_IntelMonsterExpose:GetCurrentTrackManualID()
  return self:GetIntelMonsterExposeSystem():GetCurrentTrackManualID()
end

function SM_Common_IntelMonsterExpose:ReportTargetMapPoint(ManualID, EventID)
  self:GetIntelMonsterExposeSystem():ReportTargetMapPoint(ManualID, EventID)
end

function SM_Common_IntelMonsterExpose:ReportGotoMapPoint(ManualID, EventID)
  self:GetIntelMonsterExposeSystem():ReportGotoMapPoint(ManualID, EventID)
end

function SM_Common_IntelMonsterExpose:RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
  return self:GetIntelMonsterExposeSystem():RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
end

function SM_Common_IntelMonsterExpose:UnRegisterOnTrackTargetChangedDelegate(BindID)
  self:GetIntelMonsterExposeSystem():UnRegisterOnTrackTargetChangedDelegate(BindID)
end

return SM_Common_IntelMonsterExpose
