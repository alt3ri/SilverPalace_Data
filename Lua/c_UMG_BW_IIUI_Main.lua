local c_UMG_BW_IIUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TopButtonList_HorizontalBox_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TopButtonList_RichText_Visibility_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.TopButtonList_RichText_Skip_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = 0
  self.WidgetBinding.TopButtonList_Btn_Close_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Skip_Text", 1080100011)
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Visibility_Text", 1080100010)
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
  self.CluePanel_Lua = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/EntryController/lt_BW_IIUI_Controller_CluePanel").New(self.WidgetBP.ClueList, self)
  self.CluePointMap = {}
  self.CaseInspectModule = self:GetOtherSubModule("CaseInspectModule")
  if self.CaseInspectModule then
    self.CaseInspectModule:BindCaseInspectCountdownEnd(self, self.ShowSkip)
  end
end

function c_UMG_BW_IIUI_Main:OnUnInitialize()
  if self.CaseInspectModule then
    self.CaseInspectModule:UnBindCaseInspectCountdownEnd()
  end
  self:ClearCluePoint()
  self.CluePanel_Lua:OnDestruct()
end

function c_UMG_BW_IIUI_Main:OnShow()
  self:AddOperation()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BW_IIUI_Main:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.DelegateID_CluePointMap then
    for k, v in pairs(self.CluePointMap or {}) do
      v.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
    end
    self.InspectItemUISystem:HideCluePointByDelegateID(self.DelegateID_CluePointMap)
  end
  self:RemoveOperation()
end

function c_UMG_BW_IIUI_Main:OnCoreTick(DeltaTime)
  if self.bIsShow then
    self:CheckCluePointVis()
  end
end

function c_UMG_BW_IIUI_Main:Open(InClueList)
  self:ClearCluePoint()
  self.ClueList = InClueList
  self:CreateCluePoint()
  self.CluePanel_Lua:SetClueList(InClueList)
  self:InitView()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_Main:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
  self:ClearCluePoint()
end

function c_UMG_BW_IIUI_Main:CreateCluePoint()
  self.DelegateID_CluePointMap, self.CluePointMap = self.InspectItemUISystem:AddCluePointToPanel(self.ClueList, self, false)
end

function c_UMG_BW_IIUI_Main:ClearCluePoint()
  if self.DelegateID_CluePointMap then
    self.InspectItemUISystem:RemoveCluePointByDelegateID(self.DelegateID_CluePointMap)
    self.CluePointMap = {}
    self.DelegateID_CluePointMap = nil
  end
end

function c_UMG_BW_IIUI_Main:CheckCluePointVis()
  local CurShownClueIDList = self.InspectItemUISystem:GetShownClueIDList()
  local CurShownClueIDMap = {}
  for _, ClueID in ipairs(CurShownClueIDList) do
    CurShownClueIDMap[ClueID] = true
  end
  for ID, CluePoint_Lua in pairs(self.CluePointMap) do
    if CurShownClueIDMap[ID] then
      CluePoint_Lua:Show()
    else
      CluePoint_Lua:Hide()
    end
  end
end

function c_UMG_BW_IIUI_Main:ShowSkip()
  self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_BW_IIUI_Main:InitView()
  self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility = UE.ESlateVisibility.Hidden
  if self.InspectItemUISystem:CanExitCurScene() then
    self:SetWidgetLuaBindingValue("TopButtonList_Btn_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("TopButtonList_Btn_Close_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_IIUI_Main:GetCrosshairLocalPos()
  local LocalPos = UE.FVector2D(0, 0)
  if self.WidgetBP.CanvasPanel_Crosshair then
    local Geometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
    local ScreenPos = self.InspectItemUISystem:GetCrosshairScreenPos()
    UE.USlateBlueprintLibrary.ScreenToWidgetLocal(_SP.GetWorld(), Geometry, ScreenPos, LocalPos, false)
    LocalPos = UE.UKismetMathLibrary.GetAbs2D(LocalPos)
  end
  return LocalPos
end

function c_UMG_BW_IIUI_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.CaseInspectInputSystem:CheckInput(bIsTrigger, UIInputEvent.InputLogicKey, 0, 0, UIInputEvent.AxisValue, UIInputEvent.NavInputKey) then
    return true
  end
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == CurrentInputDevice and bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    end
  elseif 2 == CurrentInputDevice and not bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
      self:BindEvent_TopButtonList_Button_Skip_OnClicked()
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    end
  elseif 2 == CurrentInputDevice and bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X and self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and self.WidgetBinding.TopButtonList_Btn_Close_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
      _SP.AudioUtil.PlayAudioAt2DSync(14012)
      return true
    end
  end
  return false
end

function c_UMG_BW_IIUI_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_IIUI_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationList_Keyboard, OperationList_Gamepad = self.CaseInspectInputSystem:GetOperationTipList()
  if self.InspectItemUISystem:CanExitCurScene() then
    OperationList_Gamepad[#OperationList_Gamepad + 1] = {DescID = 1080100027}
  end
  if self.InspectItemUISystem:IsCameraCanMove() then
    table.insert(OperationList_Keyboard, 1, {DescID = 1080100016})
    table.insert(OperationList_Gamepad, 1, {DescID = 1080100017})
  end
  Controller:SetOperationOnKeyboard(OperationList_Keyboard)
  Controller:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_BW_IIUI_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_IIUI_Main:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
  if self.WidgetBinding.TopButtonList_Btn_Close_Visibility == UE.ESlateVisibility.Collapsed then
    return
  end
  self.InspectItemUISystem:OpenExitPopup()
end

function c_UMG_BW_IIUI_Main:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
  self.InspectItemUISystem:HideUI()
end

function c_UMG_BW_IIUI_Main:BindEvent_TopButtonList_Button_Skip_OnClicked()
  if self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility == UE.ESlateVisibility.Hidden then
    return
  end
  self.InspectItemUISystem:OpenSkipPopup()
end

return c_UMG_BW_IIUI_Main
