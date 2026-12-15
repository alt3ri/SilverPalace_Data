local s_CSM_P_Share = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local share_widget_name = "UMG_Profile_PlayerIShare"
local display_share_widget_step_name = "DisplayShareWidget"
local screenshot_request_source = "ProfileShare"
local navigation_disperse_wait_seconds = 0.25

function s_CSM_P_Share:OnConstruct(waiting_list)
  self._hidden_widgets = {}
  self:_BuildShareFlow()
end

function s_CSM_P_Share:OnInitialize(waiting_list)
  self._flow_ticker_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_P_Share:OnCoreTick(delta_time)
  local flow = self._share_flow
  if nil ~= flow and flow:IsRunning() then
    flow:Tick(delta_time)
  end
end

function s_CSM_P_Share:OnInitializeNetworkData(waiting_list)
end

function s_CSM_P_Share:OnActive()
end

function s_CSM_P_Share:OnClear(waiting_list)
  self:CancelShareFlow()
end

function s_CSM_P_Share:OnUnInitialize()
  self:CancelShareFlow()
  self:_CleanupShareState()
  if self._flow_ticker_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._flow_ticker_handle)
    self._flow_ticker_handle = nil
  end
  self._share_flow = nil
  self._hidden_widgets = nil
end

function s_CSM_P_Share:StartShareFlow(player_info)
  local flow = self._share_flow
  if nil == flow then
    self:_BuildShareFlow()
    flow = self._share_flow
  end
  if nil == flow or flow:IsRunning() then
    return false
  end
  if nil == player_info or nil == player_info.CurProfile or player_info.CurProfile.UID ~= _SP.NetWork:GetPlayerUID() then
    return false
  end
  if nil == self._flow_ticker_handle then
    return false
  end
  self._active_player_info = player_info
  if not flow:Execute() then
    self._active_player_info = nil
    return false
  end
  return true
end

function s_CSM_P_Share:CancelShareFlow(player_info)
  if nil ~= player_info and self._active_player_info ~= player_info then
    return
  end
  local flow = self._share_flow
  if nil ~= flow and flow:IsRunning() then
    flow:OnFlowFinish("Profile share flow cancelled")
  else
    self:_CleanupShareState()
  end
end

function s_CSM_P_Share:RequestCloseShareWidget(share_controller)
  local flow = self._share_flow
  if not (nil ~= flow and flow:IsCurrentStep(display_share_widget_step_name)) or share_controller ~= self._active_share_controller then
    return
  end
  local view_model = self._active_share_view_model
  self._active_share_controller = nil
  self._active_share_view_model = nil
  if nil ~= view_model then
    view_model:CloseWidget(share_widget_name)
  end
  flow:OnStepActionFinish(display_share_widget_step_name, "Default")
end

function s_CSM_P_Share:_BuildShareFlow()
  if self._share_flow ~= nil then
    return
  end
  local flow = require("Util/BusinessUtil/BusinessFlow").New("ProfileShareFlow")
  flow:RegisterStep("DisableInput", self, self._ShareFlow_DisableInput)
  flow:RegisterStep("HideCaptureUI", self, self._ShareFlow_HideCaptureUI)
  flow:RegisterStep("DisableNavigation", self, self._ShareFlow_DisableNavigation, navigation_disperse_wait_seconds)
  flow:RegisterStep("WaitRenderFrame", self, self._ShareFlow_WaitRenderFrame)
  flow:RegisterStep("CaptureSlateWindow", self, self._ShareFlow_CaptureSlateWindow)
  flow:RegisterStep(display_share_widget_step_name, self, self._ShareFlow_DisplayShareWidget)
  flow:RegisterFinal(self, self._ShareFlow_Final)
  self._share_flow = flow
end

function s_CSM_P_Share:_ShareFlow_DisableInput(flow, step_name, action_name)
  self._capture_input_blocked = true
  _SP.UIManager:DisableInput(screenshot_request_source)
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_Share:_ShareFlow_DisableNavigation(flow, step_name, action_name)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  self._capture_navigation_blocked = true
  _SP.UIManager:DeactiveUINavigation(screenshot_request_source)
end

function s_CSM_P_Share:_ShareFlow_HideCaptureUI(flow, step_name, action_name)
  self._hidden_widgets = self._hidden_widgets or {}
  _SP.SPUtil.ResetTable(self._hidden_widgets)
  local visibility_show = UE.ESlateVisibility.SelfHitTestInvisible
  local visibility_hide = UE.ESlateVisibility.Hidden
  local socialization_ui = self:GetOtherSubModule("SocializationUI")
  local main_frame_controller = nil ~= socialization_ui and nil ~= socialization_ui.GetMainFrameController and socialization_ui:GetMainFrameController() or nil
  local main_frame_widget = nil ~= main_frame_controller and main_frame_controller.WidgetBP or nil
  if nil ~= main_frame_widget then
    self:_SetCaptureWidgetVisibility(main_frame_widget.UMG_Common_Top, visibility_hide)
  end
  local player_info = self._active_player_info
  local player_info_widget = nil ~= player_info and player_info.PlayerInfoWidget or nil
  local player_information = nil ~= player_info_widget and player_info_widget.PlayerInformation or nil
  local player_uid = nil ~= player_information and player_information.PlayerUID or nil
  self:_SetCaptureWidgetVisibility(nil ~= player_information and player_information.Btn_More or nil, visibility_hide)
  self:_SetCaptureWidgetVisibility(nil ~= player_information and player_information.PlayerHead and player_information.PlayerHead.UMG_Common_RedDot or nil, visibility_hide)
  self:_SetCaptureWidgetVisibility(nil ~= player_info_widget and player_info_widget.WidgetSwitcher_BtnState or nil, visibility_hide)
  self:_SetCaptureWidgetVisibility(nil ~= player_uid and player_uid.Img_Copy or nil, visibility_hide)
  self:_SetCaptureWidgetVisibility(nil ~= player_uid and player_uid.UMG_InputPrompt or nil, visibility_hide)
  self:_SetCaptureWidgetVisibility(nil ~= player_info_widget and nil ~= player_info_widget.PersonalSignature and player_info_widget.PersonalSignature.Img_Icon or nil, visibility_hide)
  if nil ~= player_information then
    for i = 1, 3 do
      local display_character_widget = player_information["ProfileItem0" .. i]
      if nil ~= display_character_widget then
        self:_SetCaptureWidgetVisibility(display_character_widget.Img_HaveBg, visibility_show)
        self:_SetCaptureWidgetVisibility(display_character_widget.Img_NormalBg, visibility_hide)
      end
    end
  end
  if nil ~= _SP.UIManager.BottomPlayerInfoWidget then
    self:_SetCaptureWidgetVisibility(_SP.UIManager.BottomPlayerInfoWidget.Img_Line, visibility_hide)
    self:_SetCaptureWidgetVisibility(_SP.UIManager.BottomPlayerInfoWidget.WidgetSwitcher_Signal, visibility_hide)
    self:_SetCaptureWidgetVisibility(_SP.UIManager.BottomPlayerInfoWidget.Txt_TestTips, visibility_hide)
  end
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_Share:_ShareFlow_WaitRenderFrame(flow, step_name, action_name)
  self._render_ticker_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnCaptureRenderFrame)
  if self._render_ticker_handle == nil then
    flow:OnFlowFinish("Failed to register render-frame ticker")
  end
end

function s_CSM_P_Share:_OnCaptureRenderFrame(delta_time)
  if self._render_ticker_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._render_ticker_handle)
    self._render_ticker_handle = nil
  end
  local flow = self._share_flow
  if nil ~= flow and flow:IsCurrentStep("WaitRenderFrame") then
    flow:OnStepActionFinish("WaitRenderFrame", "Default")
  end
end

function s_CSM_P_Share:_ShareFlow_CaptureSlateWindow(flow, step_name, action_name)
  local screenshot = self:GetOtherSubModule("Screenshot")
  if nil == screenshot then
    self:_ShowCaptureError(UE.ESPScreenshotErrorCode.ResourceUnavailable)
    flow:OnFlowFinish("Screenshot module unavailable")
    return
  end
  local error_code, handle_id = screenshot:CaptureFullScreen(UE.ESPScreenshotType.SlateWindow, screenshot_request_source, self, self._OnScreenshotCaptured, flow, step_name, action_name)
  if (error_code ~= UE.ESPScreenshotErrorCode.Success or nil == handle_id or handle_id <= 0) and flow:IsCurrentStep(step_name) then
    self:_ShowCaptureError(error_code)
    flow:OnFlowFinish("SlateWindow capture failed")
  end
end

function s_CSM_P_Share:_OnScreenshotCaptured(handle_id, error_code, flow, step_name, action_name)
  if flow ~= self._share_flow or not flow:IsCurrentStep(step_name) then
    if error_code == UE.ESPScreenshotErrorCode.Success then
      self:_ReleaseScreenshotHandle(handle_id)
    end
    return
  end
  if error_code ~= UE.ESPScreenshotErrorCode.Success or nil == handle_id or handle_id <= 0 then
    self:_ShowCaptureError(error_code)
    flow:OnFlowFinish("SlateWindow capture failed")
    return
  end
  self._screenshot_handle_id = handle_id
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_Share:_ShareFlow_DisplayShareWidget(flow, step_name, action_name)
  local player_info = self._active_player_info
  local host_controller = nil ~= player_info and player_info.HostController or nil
  local view_model = nil ~= host_controller and host_controller.ViewModel or nil
  if nil == view_model then
    flow:OnFlowFinish("Profile ViewModel unavailable")
    return
  end
  local share_controller = view_model:GetWidgetLuaObject(share_widget_name)
  if nil == share_controller or nil == share_controller.InitData then
    flow:OnFlowFinish("Share Controller unavailable")
    return
  end
  local handle_id = self._screenshot_handle_id
  if not share_controller:InitData(handle_id) then
    flow:OnFlowFinish("Share Controller initialization failed")
    return
  end
  self._active_share_controller = share_controller
  self._active_share_view_model = view_model
  local open_result = view_model:OpenWidget(share_widget_name)
  if false == open_result then
    self._active_share_controller = nil
    self._active_share_view_model = nil
    if nil ~= share_controller.ResetData then
      share_controller:ResetData(handle_id)
    end
    flow:OnFlowFinish("Share Widget opening failed")
    return
  end
  if nil ~= self._hidden_widgets then
    for _, hidden_widget in ipairs(self._hidden_widgets) do
      if nil ~= hidden_widget.widget then
        hidden_widget.widget:SetVisibility(hidden_widget.visibility)
      end
    end
    _SP.SPUtil.ResetTable(self._hidden_widgets)
  end
  self:_ReleaseCaptureInputBlocks()
end

function s_CSM_P_Share:_ShareFlow_Final(flow, step_name, action_name)
  self:_CleanupShareState()
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_Share:_ReleaseCaptureInputBlocks()
  if self._capture_navigation_blocked then
    self._capture_navigation_blocked = false
    _SP.UIManager:ActiveUINavigation(screenshot_request_source)
  end
  if self._capture_input_blocked then
    self._capture_input_blocked = false
    _SP.UIManager:EnableInput(screenshot_request_source)
  end
end

function s_CSM_P_Share:_SetCaptureWidgetVisibility(widget, visibility)
  if nil == widget then
    return
  end
  local visibility_before = widget:GetVisibility()
  if visibility_before == visibility then
    return
  end
  self._hidden_widgets = self._hidden_widgets or {}
  self._hidden_widgets[#self._hidden_widgets + 1] = {widget = widget, visibility = visibility_before}
  widget:SetVisibility(visibility)
end

function s_CSM_P_Share:_ShowCaptureError(error_code)
  local popup = self:GetOtherSubModule("Popup")
  if nil ~= popup and nil ~= popup.ShowToastWidget then
    popup:ShowToastWidget(string.format("UnknownError: %d", error_code))
  end
end

function s_CSM_P_Share:_ReleaseScreenshotHandle(handle_id)
  if nil == handle_id or handle_id <= 0 then
    return
  end
  local screenshot = self:GetOtherSubModule("Screenshot")
  if nil ~= screenshot then
    screenshot:ReleaseScreenshot(handle_id)
  end
end

function s_CSM_P_Share:_CleanupShareState()
  if self._render_ticker_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._render_ticker_handle)
    self._render_ticker_handle = nil
  end
  local share_controller = self._active_share_controller
  local view_model = self._active_share_view_model
  self._active_share_controller = nil
  self._active_share_view_model = nil
  if nil ~= share_controller then
    if nil ~= view_model then
      view_model:CloseWidget(share_widget_name)
    end
    if nil ~= share_controller.ResetData then
      share_controller:ResetData(self._screenshot_handle_id)
    end
  end
  if nil ~= self._hidden_widgets then
    for _, hidden_widget in ipairs(self._hidden_widgets) do
      if nil ~= hidden_widget.widget then
        hidden_widget.widget:SetVisibility(hidden_widget.visibility)
      end
    end
    _SP.SPUtil.ResetTable(self._hidden_widgets)
  end
  local handle_id = self._screenshot_handle_id
  self._screenshot_handle_id = nil
  self:_ReleaseScreenshotHandle(handle_id)
  self._active_player_info = nil
  self:_ReleaseCaptureInputBlocks()
end

return s_CSM_P_Share
