local s_CSM_P_PopupSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PopupSystem:OnConstruct(waitingList)
  self.toastList = {}
  self.front = 0
  self.rear = 0
  self.isFadeIn = {}
  self.isFadeOut = {
    [0] = true
  }
  self.ScenarioOptionIsClose = false
  self.isToastLisChange = {}
  self.contentTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.contentTimer:Bind(self, self.OnContentChange)
  self.OnPlayFadeOut = _SP.DeclarationUtil.LuaDelegate()
  self.ScenarioOptionTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.ScenarioOptionTimer:Bind(self, self.OnScenarioOptionTimer)
  self.dialogQueue = {}
  self.DialogSwitcherHandle = nil
end

function s_CSM_P_PopupSystem:OnInitialize(waitingList)
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SystemFunctionControllerHandle2 = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CommonDialog)
    self.SystemFunctionControllerHandle2:RegisterOnSystemFunctionActive(self, self.OnOpenDialogTemp)
    self.SystemFunctionControllerHandle2:RegisterOnSystemFunctionDeActive(self, self.OnCloseDialogWidget)
    self.SystemFunctionControllerHandle2:RegisterOnSystemFunctionUpdate(self, self.OnOpenDialogUpdate)
    self.SystemFunctionControllerHandle3 = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CommonPropsTips)
    self.SystemFunctionControllerHandle3:RegisterOnSystemFunctionActive(self, self.OnOpenPropsTips)
    self.SystemFunctionControllerHandle3:RegisterOnSystemFunctionDeActive(self, self.OnClosePropsTips)
    self.SystemFunctionControllerHandle4 = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ExitDialog)
    self.SystemFunctionControllerHandle4:RegisterOnSystemFunctionActive(self, self.OpenConfirmAndPausePopupTemp)
    self.SystemFunctionControllerHandle4:RegisterOnSystemFunctionDeActive(self, self.OnCloseDungeonsExitDialog)
    self.AnnotationPopupHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.AnnotationPopup)
    self.AnnotationPopupHandle:RegisterOnSystemFunctionActive(self, self.OnOpenAnnotationPopup)
    self.AnnotationPopupHandle:RegisterOnSystemFunctionDeActive(self, self.OnCloseAnnotationPopup)
  end
end

function s_CSM_P_PopupSystem:OnUnInitialize()
  if self.contentTimer ~= nil then
    self.contentTimer:UnBind()
    self.contentTimer:Reset()
    self.contentTimer = nil
  end
  if nil ~= self.ScenarioOptionTimer then
    self.ScenarioOptionTimer:UnBind()
    self.ScenarioOptionTimer:Reset()
    self.ScenarioOptionTimer = nil
  end
  if nil ~= self.SystemFunctionControllerHandle2 then
    self.SystemFunctionControllerHandle2:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle2:UnRegisterOnSystemFunctionDeActive()
  end
  if nil ~= self.SystemFunctionControllerHandle3 then
    self.SystemFunctionControllerHandle3:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle3:UnRegisterOnSystemFunctionDeActive()
  end
  if nil ~= self.SystemFunctionControllerHandle4 then
    self.SystemFunctionControllerHandle4:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle4:UnRegisterOnSystemFunctionDeActive()
  end
  if nil ~= self.AnnotationPopupHandle then
    self.AnnotationPopupHandle:UnRegisterOnSystemFunctionActive()
    self.AnnotationPopupHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_CSM_P_PopupSystem:OnActive()
end

function s_CSM_P_PopupSystem:OnClear(waitingList)
end

function s_CSM_P_PopupSystem:OnScenarioOptionTimer()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:CloseWidget("UMG_Popup_ScenarioOption")
end

function s_CSM_P_PopupSystem:OnContentChange()
  self.OnPlayFadeOut:ExecuteIfBind()
end

function s_CSM_P_PopupSystem:OnCoreTick(DeltaTime)
  if self.contentTimer then
    self.contentTimer:TickEvent(DeltaTime)
    if self.isFadeIn[self.front] then
      self.contentTimer:Start(false, self.ParentSubModule.SubModuleConfig.ShowToastTime)
    end
  end
  if self.ScenarioOptionTimer then
    self.ScenarioOptionTimer:TickEvent(DeltaTime)
    if self.ScenarioOptionIsClose then
      self.ScenarioOptionTimer:Start(false, self.ParentSubModule.SubModuleConfig.ScenarioOptionOutOption)
      self.ScenarioOptionIsClose = false
    end
  end
end

function s_CSM_P_PopupSystem:GetToastListLen()
  if 0 == self.rear then
    return 0
  else
    return self.rear - self.front + 1
  end
end

function s_CSM_P_PopupSystem:OnOpenCreateRole()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_Popup_CreateRole")
end

function s_CSM_P_PopupSystem:ShowToastWidget(Content)
  self:ShowToastWidgetParams(Content)
end

function s_CSM_P_PopupSystem:ShowToastWidgetByID(ContentID, LocalizeMark, ...)
  local args = {
    ContentID = ContentID,
    LocalizeMark = LocalizeMark,
    others = {
      ...
    }
  }
  self:ShowToastWidgetParams(args)
end

function s_CSM_P_PopupSystem:ShowToastWidgetParams(Params)
  self.rear = self.rear + 1
  self.toastList[self.rear] = Params
  self.isToastLisChange[self.rear] = true
  self:ShowToastInfo()
end

function s_CSM_P_PopupSystem:ShowToastInfo()
  if 0 == self:GetToastListLen() then
    return
  end
  self.front = self.front + 1
  local value = self.toastList[self.front]
  if self.contentTimer and self.contentTimer:IsStart() then
    self.contentTimer:Reset()
  end
  local viewModel = self.ParentSubModule:GetViewModel()
  if not viewModel then
    _SP.Logger.LogWarn("s_CSM_P_PopupSystem:ShowToastInfo() viewModel is nil")
    return
  end
  local commonToastWidget = viewModel:GetWidgetLuaObject("UMG_Common_Toast")
  if not commonToastWidget then
    _SP.Logger.LogWarn("s_CSM_P_PopupSystem:ShowToastInfo()  viewModel:GetWidgetLuaObjectUMG_Common_Toast is nil")
    return
  end
  viewModel:GetWidgetBlueprintObject("UMG_Common_Toast"):SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if type(value) == "table" then
    commonToastWidget:ShowContent(value, self.front)
  else
    commonToastWidget:SetContent(value, self.front)
  end
end

function s_CSM_P_PopupSystem:OnShowPropsTips(Params, DependentGroup)
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    local CustomDependentGroups
    if type(DependentGroup) == "string" then
      CustomDependentGroups = {DependentGroup}
    end
    Controller:SwitchGroupByUserOperation("CommonPropsTips", Params, "CommonPropsTips", nil ~= CustomDependentGroups and {DependentGroups = CustomDependentGroups} or nil)
  else
    self:OnOpenPropsTips(Params)
  end
end

function s_CSM_P_PopupSystem:OnOpenPropsTips(Params)
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_Popup_PropsTips")
  local UMG_Popup_PropsTips = viewModel:GetWidgetLuaObject("UMG_Popup_PropsTips")
  UMG_Popup_PropsTips:InitData(Params)
end

function s_CSM_P_PopupSystem:OnClosePropsTips()
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_Popup_PropsTips")
end

function s_CSM_P_PopupSystem:OnOpenDialog(args)
  if self:GetDialogStackLen() > 0 then
    self:OnOpenDialogTemp(args)
    return
  end
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    Controller:SwitchGroupBySystemLogic("CommonDialog", args, "CommonDialog")
  else
    self:OnOpenDialogTemp(args)
  end
end

function s_CSM_P_PopupSystem:OpenConfirmAndPausePopup(args)
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    Controller:SwitchGroupByUserOperation("ExitDialog", args, "ExitDialog")
  else
    self:OpenConfirmAndPausePopupTemp(args)
  end
end

function s_CSM_P_PopupSystem:OnOpenDialogTemp(args, bUpdate)
  if args.SwitcherHandle then
    self.DialogSwitcherHandle = args.SwitcherHandle
    self.subPopupType = args.ActiveParams.CommonDialog.subPopupType
  else
    self.subPopupType = args.subPopupType
  end
  self.subPopupType = self.subPopupType or self.ParentSubModule.DefaultSubPopupType
  local viewModel = self.ParentSubModule:GetViewModel()
  if not viewModel then
    return
  end
  local popupDialogWidget = viewModel:GetWidgetLuaObject(self.subPopupType)
  if not popupDialogWidget then
    return
  end
  popupDialogWidget:InitData(args, bUpdate)
  viewModel:OpenWidget(self.subPopupType)
  table.insert(self.dialogQueue, self.subPopupType)
end

function s_CSM_P_PopupSystem:GetDialogStackLen()
  return #self.dialogQueue
end

function s_CSM_P_PopupSystem:OnRequestCloseDialog(objName, widget)
  local viewModel = self.ParentSubModule:GetViewModel()
  table.remove(self.dialogQueue, 1)
  if self:GetDialogStackLen() > 0 then
    local Type = self.dialogQueue[1]
    if viewModel and Type ~= objName then
      viewModel:CloseWidget(objName)
    end
    self.subPopupType = Type
  elseif self.DialogSwitcherHandle then
    self.DialogSwitcherHandle:OnSystemExit()
    self.DialogSwitcherHandle = nil
  elseif viewModel then
    viewModel:CloseWidget(objName)
  end
end

function s_CSM_P_PopupSystem:ClearSubPopupType()
  self.subPopupType = nil
end

function s_CSM_P_PopupSystem:OnOpenDialogUpdate(args)
  self:OnOpenDialogTemp(args, true)
end

function s_CSM_P_PopupSystem:OnCloseDialog()
  local dialogObjName = self.subPopupType or self.ParentSubModule.DefaultSubPopupType
  local viewModel = self.ParentSubModule:GetViewModel()
  local UMG_Popup_Dialog = viewModel:GetWidgetLuaObject(dialogObjName)
  if UMG_Popup_Dialog then
    UMG_Popup_Dialog:ClosePopup_Base()
  end
  self:ClearSubPopupType()
end

function s_CSM_P_PopupSystem:OpenConfirmAndPausePopupTemp(args)
  local viewModel = self.ParentSubModule:GetViewModel()
  local popupDialogWidget = viewModel:GetWidgetLuaObject("UMG_DungeonsExitDialog")
  popupDialogWidget:Init(args)
  viewModel:OpenWidget("UMG_DungeonsExitDialog")
  _SP.AudioUtil.PlayAudioAt2DSync(14029)
  self.SystemFunctionControllerHandle4:OnSystemFunctionActiveFinish()
end

function s_CSM_P_PopupSystem:OnCloseDungeonsExitDialog()
  local viewModel = self.ParentSubModule:GetViewModel()
  local UMG_Popup_Dialog = viewModel:GetWidgetLuaObject("UMG_DungeonsExitDialog")
  if UMG_Popup_Dialog then
    UMG_Popup_Dialog:ClosePopup()
    self.SystemFunctionControllerHandle4:OnSystemFunctionDeActiveFinish()
  end
end

function s_CSM_P_PopupSystem:OnCloseDialogWidget()
  local dialogObjName = self.subPopupType or self.ParentSubModule.DefaultSubPopupType
  self.ParentSubModule:GetViewModel():CloseWidget(dialogObjName)
  self:ClearSubPopupType()
  self.DialogSwitcherHandle = nil
  self.dialogQueue = {}
end

function s_CSM_P_PopupSystem:IsDialogOpened()
  local dialogObjName = self.subPopupType or self.ParentSubModule.DefaultSubPopupType
  local viewModel = self.ParentSubModule:GetViewModel()
  local WidgetObject = viewModel:GetWidgetBlueprintObject(dialogObjName)
  return nil ~= WidgetObject and WidgetObject:IsVisible()
end

function s_CSM_P_PopupSystem:OnShowOptions(Lines, luaObject, callback, ...)
  local viewModel = self.ParentSubModule:GetViewModel()
  local popupScenarioOption = viewModel:GetWidgetLuaObject("UMG_Popup_ScenarioOption")
  popupScenarioOption:ShowOptions(Lines, luaObject, callback, ...)
  viewModel:OpenWidget("UMG_Popup_ScenarioOption")
end

function s_CSM_P_PopupSystem:OnCloseCurrencyList()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:CloseWidget("UMG_Common_CurrencyList")
end

function s_CSM_P_PopupSystem:OnOpenCharacterFilter(args)
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_Common_Character_Filter")
  local popupDialogWidget = viewModel:GetWidgetLuaObject("UMG_Common_Character_Filter")
  popupDialogWidget:Init(args)
end

function s_CSM_P_PopupSystem:OnCloseCharacterFilter()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:CloseWidget("UMG_Common_Character_Filter")
end

function s_CSM_P_PopupSystem:OnOpenGemFilter(args)
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_Common_Gem_Filter")
  local popupDialogWidget = viewModel:GetWidgetLuaObject("UMG_Common_Gem_Filter")
  popupDialogWidget:Init(args)
end

function s_CSM_P_PopupSystem:OnOpenAnnotationPopup(Params)
  self.AnnotationSwitcherHandle = Params.SwitcherHandle
  local AnnotationPopup_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Common_AnnotationPopup")
  AnnotationPopup_Lua:Open(Params.ActiveParams.OpenAnnotation)
end

function s_CSM_P_PopupSystem:OnCloseAnnotationPopup()
end

function s_CSM_P_PopupSystem:ExitAnnotation()
  if self.AnnotationSwitcherHandle then
    self.AnnotationSwitcherHandle:OnSystemExit()
    self.AnnotationSwitcherHandle = nil
  end
end

function s_CSM_P_PopupSystem:OnOpenConfirmText(args)
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_Popup_Confirm_Text")
  local popupConfirmTextWidget = viewModel:GetWidgetLuaObject("UMG_Popup_Confirm_Text")
  popupConfirmTextWidget:Init(args)
end

function s_CSM_P_PopupSystem:OnCloseConfirmText()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:CloseWidget("UMG_Popup_Confirm_Text")
end

function s_CSM_P_PopupSystem:ShowPaymentDueReminderPopup(Params)
  local TitleDescID = 1010700254
  local ContentDescID = 1010700255
  local CountDownDescID = 1010700283
  local EndTime = tonumber(Params.EndTime)
  local TipStaticText
  local bOver14Days = false
  if nil ~= EndTime and EndTime > 0 and _SP.GameTimeClockSystem:IsServerTimeValid() then
    bOver14Days = EndTime <= _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  if bOver14Days then
    ContentDescID = 1010700282
    TipStaticText = _SP.MultiLanguageManager:GetLanguageTransData(1010700295)
    EndTime = nil
  end
  local Args = {
    subPopupType = Params.subPopupType,
    title = _SP.MultiLanguageManager:GetLanguageTransData(TitleDescID),
    content = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(ContentDescID), "<_S_Red36_B>" .. "-" .. tostring(Params.Amount) .. "</>"),
    tipPrefix = _SP.MultiLanguageManager:GetLanguageTransData(CountDownDescID),
    tipStaticText = TipStaticText,
    endTime = EndTime,
    ConfirmDescId = 1010700253,
    confirmCallBack = Params.confirmCallback,
    cancelCallBack = Params.cancelCallback or function()
    end,
    countdownEndCallBack = Params.countdownEndCallBack,
    luaObject = Params.luaObject
  }
  self:OnOpenDialog(Args)
end

return s_CSM_P_PopupSystem
