local s_CSM_SUI_MainFrame = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUI_MainFrame:OnConstruct()
end

function s_CSM_SUI_MainFrame:OnInitialize()
end

function s_CSM_SUI_MainFrame:OnUnInitialize()
end

function s_CSM_SUI_MainFrame:GetMainFrameWidgetName()
  return "UMG_Socialization_MainFrame"
end

function s_CSM_SUI_MainFrame:GetMainFrameController()
  local viewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  if nil == viewModel then
    return nil
  end
  return viewModel:GetWidgetLuaObject(self:GetMainFrameWidgetName())
end

function s_CSM_SUI_MainFrame:RegisterMainFrameContent(controller)
  if nil == controller then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:RegisterMainFrameContent: Parameter controller is nil !")
    return false
  end
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:RegisterMainFrameContent: Main frame controller not found !")
    return false
  end
  local slot_content_widget = main_frame_controller.WidgetBP.Slot_Content
  if nil == slot_content_widget then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:RegisterMainFrameContent: Slot_Content not found !")
    return false
  end
  if slot_content_widget:HasAnyChildren() then
    slot_content_widget:ClearChildren()
  end
  return _SP.UIUtil.AddChildToPanel(slot_content_widget, main_frame_controller.WidgetBP, main_frame_controller.ControllerID, controller.WidgetBP, controller.ControllerID)
end

function s_CSM_SUI_MainFrame:UnRegisterMainFrameContent(controller)
  if nil == controller then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:UnRegisterMainFrameContent: Parameter controller is nil !")
    return false
  end
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:UnRegisterMainFrameContent: Main frame controller not found !")
    return false
  end
  local slot_content_widget = main_frame_controller.WidgetBP.Slot_Content
  if nil == slot_content_widget then
    _SP.Logger.LogError("s_CSM_SUI_MainFrame:UnRegisterMainFrameContent: Slot_Content not found !")
    return false
  end
  return _SP.UIUtil.RemoveChildFromPanel(slot_content_widget, controller.WidgetBP, controller.ControllerID)
end

function s_CSM_SUI_MainFrame:HideTabUI()
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    _SP.Logger.LogWarn("[s_CSM_SUI_MainFrame:HideTabUI] Main frame controller not found !")
    return
  end
  main_frame_controller:HideTabUI()
end

function s_CSM_SUI_MainFrame:ShowTabUI()
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    _SP.Logger.LogWarn("[s_CSM_SUI_MainFrame:ShowTabUI] Main frame controller not found !")
    return
  end
  main_frame_controller:ShowTabUI()
end

function s_CSM_SUI_MainFrame:SetProfileBg(BgHUDIconPath)
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    _SP.Logger.LogWarn("[s_CSM_SUI_MainFrame:SetProfileBg] Main frame controller not found !")
    return
  end
  main_frame_controller:SetProfileBg(BgHUDIconPath)
end

function s_CSM_SUI_MainFrame:RevertCommonBg()
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller then
    return
  end
  main_frame_controller:RevertCommonBg()
end

return s_CSM_SUI_MainFrame
