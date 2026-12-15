local SM_Common_Guide_CheckList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Guide_CheckList.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Guide_CheckList/SMC_Common_Guide_CheckList"):New()
SM_Common_Guide_CheckList.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Guide_CheckList/SL_Common_Guide_CheckList"):New()

function SM_Common_Guide_CheckList:OnConstruct(MainModuleConfig)
end

function SM_Common_Guide_CheckList:OnInitialize(MainModuleConfig)
end

function SM_Common_Guide_CheckList:OnUnInitialize()
end

function SM_Common_Guide_CheckList:NeedAutoTickSystem()
  return true
end

function SM_Common_Guide_CheckList:StartGuide(GuideID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:StartGuide - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:StartGuide(GuideID)
end

function SM_Common_Guide_CheckList:EndGuide()
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:SkipGuide - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:EndGuide()
end

function SM_Common_Guide_CheckList:IsGuiding(GuideID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:StartGuide - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:StartGuide(GuideID)
end

function SM_Common_Guide_CheckList:RegisterGuideStartDelegate(LuaObj, Callback)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:RegisterGuideStartDelegate - CheckListSystem is nil")
    return
  end
  return self.SubSystems.CheckListSystem:RegisterGuideStartDelegate(LuaObj, Callback)
end

function SM_Common_Guide_CheckList:UnRegisterGuideStartDelegate(BindID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:RegisterGuideStartDelegate - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:UnRegisterGuideStartDelegate(BindID)
end

function SM_Common_Guide_CheckList:OnCurrentListAnimationEnd(GroupID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:OnCurrentListAnimationEnd - CheckListSystem is nil")
    return
  end
  return self.SubSystems.CheckListSystem:OnCurrentListAnimationEnd(GroupID)
end

function SM_Common_Guide_CheckList:RegisterGuideEndDelegate(LuaObj, Callback)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:RegisterGuideEndDelegate - CheckListSystem is nil")
    return
  end
  return self.SubSystems.CheckListSystem:RegisterGuideEndDelegate(LuaObj, Callback)
end

function SM_Common_Guide_CheckList:UnRegisterGuideEndDelegate(BindID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:UnRegisterGuideEndDelegate - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:UnRegisterGuideEndDelegate(BindID)
end

function SM_Common_Guide_CheckList:RegisterGuideItemTriggerDelegate(LuaObj, Callback)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:RegisterGuideItemTriggerDelegate - CheckListSystem is nil")
    return
  end
  return self.SubSystems.CheckListSystem:RegisterGuideItemTriggerDelegate(LuaObj, Callback)
end

function SM_Common_Guide_CheckList:UnRegisterGuideItemTriggerDelegate(BindID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:UnRegisterGuideItemTriggerDelegate - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:UnRegisterGuideItemTriggerDelegate(BindID)
end

function SM_Common_Guide_CheckList:RegisterGuideGroupTriggerDelegate(LuaObj, Callback)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:RegisterGuideGroupTriggerDelegate - CheckListSystem is nil")
    return
  end
  return self.SubSystems.CheckListSystem:RegisterGuideGroupTriggerDelegate(LuaObj, Callback)
end

function SM_Common_Guide_CheckList:UnRegisterGuideGroupTriggerDelegate(BindID)
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:UnRegisterGuideGroupTriggerDelegate - CheckListSystem is nil")
    return
  end
  self.SubSystems.CheckListSystem:UnRegisterGuideGroupTriggerDelegate(BindID)
end

function SM_Common_Guide_CheckList:GetRunningGuideGroup()
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:SkipGuide - CheckListSystem is nil")
    return {}, 0
  end
  return self.SubSystems.CheckListSystem:GetRunningGuideGroup()
end

function SM_Common_Guide_CheckList:IsGuideStarted()
  if not self.SubSystems.CheckListSystem then
    _SP.Logger.LogError("SM_Common_Guide_CheckList:IsGuideStarted - CheckListSystem is nil")
    return false
  end
  return self.SubSystems.CheckListSystem:IsGuideStarted()
end

return SM_Common_Guide_CheckList
