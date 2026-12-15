local SM_Common_UIGraphicHandBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_UIGraphicHandBook.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UIGraphicHandBook/SMC_Common_UIGraphicHandBook"):New()
SM_Common_UIGraphicHandBook.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UIGraphicHandBook/SL_Common_UIGraphicHandBook"):New()

function SM_Common_UIGraphicHandBook:OnConstruct(MainModuleConfig)
end

function SM_Common_UIGraphicHandBook:OnInitialize(MainModuleConfig)
end

function SM_Common_UIGraphicHandBook:OnUnInitialize()
end

function SM_Common_UIGraphicHandBook:NeedAutoTickSystem()
  local manager = self.SubSystems.ShortcutManager
  if manager then
    return manager:GetQueueLength() > 0 or manager:IsGuiding()
  end
  return false
end

function SM_Common_UIGraphicHandBook:StopGuide(reason, reason_param)
  local manager = self.SubSystems.ShortcutManager
  if manager then
    return manager:StopGuide(reason, reason_param)
  end
  return false
end

function SM_Common_UIGraphicHandBook:OnGuideComplete(guidebook_id, reason, reason_param, is_all_pages_viewed)
  local manager = self.SubSystems.ShortcutManager
  if manager then
    return manager:OnGuideComplete(guidebook_id, reason, reason_param, is_all_pages_viewed or false)
  end
  return false
end

return SM_Common_UIGraphicHandBook
