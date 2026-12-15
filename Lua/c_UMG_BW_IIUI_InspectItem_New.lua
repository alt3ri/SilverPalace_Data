local c_UMG_BW_IIUI_InspectItem_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_InspectItem_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Toast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Toast_RichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_HorizontalBox_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Visibility_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Fininsh_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Fininsh_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.TopButtonList_RichText_Skip_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = 1
  self.WidgetBinding.TopButtonList_Btn_Close_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Skip_Text", 1080100011)
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Visibility_Text", 1080100010)
  self.WidgetBinding.Btn_Fininsh_Text_Info_Text = ""
  self.WidgetBinding.Btn_Fininsh_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Txt_Info_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Txt_Info_Text = ""
  self.WidgetBinding.Toast_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Toast_RichTextBlock_Content_Text = ""
  self:SetWidgetLuaBindingLocalizedText("Btn_Fininsh_Text_Info_Text", 1080100029)
  self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", 1080100008)
  self:SetWidgetLuaBindingLocalizedText("Toast_RichTextBlock_Content_Text", 1080100009)
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
  self.CluePanel_Lua = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/EntryController/lt_BW_IIUI_Controller_CluePanel").New(self.WidgetBP.ClueList, self)
  self.ClueList = {}
  self.CluePointMap = {}
  self.CanFocusClueIDList = {}
  self.CollectedCount = 0
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.CenterPos = ViewportSize / 2
  self.bCanCheckCluePointVis = false
  self.TimerOfCheckCluePointVis = 0.5
  self.Timer_CheckCluePointVis = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CheckCluePointVis:Bind(self, self.EnableCheckCluePointVis)
  self.TimeOfSwitchInterval = 0.2
  self.Timer_SwitchInterval = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_SwitchInterval:Bind(self, self.DoNothing)
  self.OnCollectAnimationFinishedHandle = self.InspectItemUISystem:RegisterOnCollectAnimationFinished(self, self.OnCollectAnimationFinished)
end

function c_UMG_BW_IIUI_InspectItem_New:OnUnInitialize()
  if self.OnCollectAnimationFinishedHandle then
    self.InspectItemUISystem:UnRegisterOnCollectAnimationFinished(self.OnCollectAnimationFinishedHandle)
    self.OnCollectAnimationFinishedHandle = nil
  end
  if self.CluePointPoolHandle then
    self.CluePointPoolHandle:ReleaseAll()
    self.CluePointPoolHandle = nil
  end
  self:ClearCluePoint()
  self.CluePanel_Lua:OnDestruct()
end

function c_UMG_BW_IIUI_InspectItem_New:OnShow()
  self:AddOperation()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BW_IIUI_InspectItem_New:OnHidden()
  self:RemoveOperation()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.DelegateID_CluePointMap then
    self.InspectItemUISystem:HideCluePointByDelegateID(self.DelegateID_CluePointMap)
  end
end

function c_UMG_BW_IIUI_InspectItem_New:OnCoreTick(DeltaTime)
  self.Timer_SwitchInterval:TickEvent(DeltaTime)
  self.Timer_CheckCluePointVis:TickEvent(DeltaTime)
  self:CheckCluePointVis()
end

function c_UMG_BW_IIUI_InspectItem_New:Open(InClueList)
  if self.CluePointPoolHandle then
    self.CluePointPoolHandle:ReleaseAll()
    self.CluePointPoolHandle = nil
  end
  self.bCanCheckCluePointVis = false
  self:ClearCluePoint()
  self.PrevShownClueIDList = {}
  self.CanFocusClueIDList = {}
  self.ClueList = InClueList
  self:CreateCluePoint()
  local CurCount = self.InspectItemUISystem:GetCollectedClueCount(self.ClueList)
  self.CollectedCount = CurCount
  self.CluePanel_Lua:SetClueList(InClueList)
  self:InitView()
  self.ViewModel:OpenWidget(self.WidgetName)
  self.Timer_CheckCluePointVis:Reset()
  self.Timer_CheckCluePointVis:Start(false, self.TimerOfCheckCluePointVis)
  if self.InspectItemUISystem:CanRotateItem() then
    self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", 1080100008)
  else
    self:SetWidgetLuaBindingValue("Txt_Info_Text", "")
  end
end

function c_UMG_BW_IIUI_InspectItem_New:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
  self:ClearCluePoint()
end

function c_UMG_BW_IIUI_InspectItem_New:InitView()
  self:SetWidgetLuaBindingValue("Btn_Fininsh_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_Info_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Toast_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_IIUI_InspectItem_New:CreateCluePoint()
  self.DelegateID_CluePointMap, self.CluePointMap = self.InspectItemUISystem:AddCluePointToPanel(self.ClueList, self, true)
end

function c_UMG_BW_IIUI_InspectItem_New:ClearCluePoint()
  if self.DelegateID_CluePointMap then
    self.InspectItemUISystem:RemoveCluePointByDelegateID(self.DelegateID_CluePointMap)
    self.DelegateID_CluePointMap = nil
    self.CluePointMap = {}
  end
end

function c_UMG_BW_IIUI_InspectItem_New:CheckCluePointVis()
  if not self.bCanCheckCluePointVis then
    return
  end
  local CanFocusClueIDList = {}
  local CurShownClueIDList = self.InspectItemUISystem:GetShownClueIDList()
  local CurShownClueIDMap = {}
  for _, ClueID in ipairs(CurShownClueIDList) do
    CurShownClueIDMap[ClueID] = true
  end
  for ID, CluePoint_Lua in pairs(self.CluePointMap) do
    if CurShownClueIDMap[ID] then
      CluePoint_Lua:Show()
      if not CluePoint_Lua.Clue.bCollected then
        CanFocusClueIDList[#CanFocusClueIDList + 1] = ID
      end
    else
      CluePoint_Lua:Hide()
    end
  end
  self:SetCanFocusClueIDList(CanFocusClueIDList)
end

function c_UMG_BW_IIUI_InspectItem_New:SetCanFocusClueIDList(CanFocusClueIDList)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if not CanFocusClueIDList or 0 == #CanFocusClueIDList then
    self.CanFocusClueIDList = {}
    self.InspectItemUISystem:SetCurFocusClueID(nil)
    return
  end
  self:SortFocusClueIDList(CanFocusClueIDList)
  self.CanFocusClueIDList = CanFocusClueIDList
  local CurFocusClueID = self.InspectItemUISystem:GetCurFocusClueID()
  if CurFocusClueID then
    local bExist = false
    for _, ClueID in pairs(self.CanFocusClueIDList) do
      if ClueID == CurFocusClueID then
        bExist = true
        break
      end
    end
    if not bExist then
      self.InspectItemUISystem:SetCurFocusClueID(self:GetClueIDNearestCenter(self.CanFocusClueIDList))
    end
  elseif 0 == #self.CanFocusClueIDList then
    self.InspectItemUISystem:SetCurFocusClueID(nil)
  else
    self.InspectItemUISystem:SetCurFocusClueID(self:GetClueIDNearestCenter(self.CanFocusClueIDList))
  end
end

function c_UMG_BW_IIUI_InspectItem_New:GetClueIDNearestCenter(FocusClueIDList)
  if not FocusClueIDList then
    return nil
  end
  local NearestClueID = FocusClueIDList[1]
  if not NearestClueID then
    return nil
  end
  local CluePoint_Lua = self.CluePointMap[NearestClueID]
  if not CluePoint_Lua then
    return nil
  end
  local CurAbsolutePosition = CluePoint_Lua:GetCurAbsolutePosition()
  if not CurAbsolutePosition then
    return NearestClueID
  end
  local NearestDistanceSquare = (self.CenterPos.X - CurAbsolutePosition.X) ^ 2 + (self.CenterPos.Y - CurAbsolutePosition.Y) ^ 2
  for i = 2, #FocusClueIDList do
    local CluePoint_Lua = self.CluePointMap[NearestClueID]
    local CurAbsolutePosition = CluePoint_Lua:GetCurAbsolutePosition()
    local DistanceSquare = (self.CenterPos.X - CurAbsolutePosition.X) ^ 2 + (self.CenterPos.Y - CurAbsolutePosition.Y) ^ 2
    if NearestDistanceSquare > DistanceSquare then
      NearestClueID = FocusClueIDList[i]
      NearestDistanceSquare = DistanceSquare
    end
  end
  return NearestClueID
end

function c_UMG_BW_IIUI_InspectItem_New:SortFocusClueIDList(FocusClueIDList)
  table.sort(FocusClueIDList, self.CompareCluePos)
end

local ZeroFVector2D = UE.FVector2D(0, 0)

function c_UMG_BW_IIUI_InspectItem_New.CompareCluePos(ClueID_A, ClueID_B)
  local CaseInspectUIModule = _SP.ModuleManager:GetSubModule("CaseInspectUIModule")
  if not CaseInspectUIModule then
    return true
  end
  local InspectItem_Lua = CaseInspectUIModule:GetViewModel():GetWidgetLuaObject("UMG_BW_IIUI_InspectItem_New")
  if not InspectItem_Lua then
    return true
  end
  local CluePoint_Lua_A = InspectItem_Lua.CluePointMap[ClueID_A]
  local CluePoint_Lua_B = InspectItem_Lua.CluePointMap[ClueID_B]
  if not CluePoint_Lua_A or not CluePoint_Lua_B then
    return true
  end
  local WidgetBP_A = CluePoint_Lua_A.WidgetBP
  local WidgetBP_B = CluePoint_Lua_B.WidgetBP
  if not WidgetBP_A or not WidgetBP_B then
    return true
  end
  local Geometry_A = WidgetBP_A:GetCachedGeometry()
  local Geometry_B = WidgetBP_B:GetCachedGeometry()
  local Position_A = UE.USlateBlueprintLibrary.LocalToAbsolute(Geometry_A, ZeroFVector2D)
  local Position_B = UE.USlateBlueprintLibrary.LocalToAbsolute(Geometry_B, ZeroFVector2D)
  CluePoint_Lua_A:SetCurAbsolutePosition(Position_A)
  CluePoint_Lua_B:SetCurAbsolutePosition(Position_B)
  return Position_A.X < Position_B.X
end

function c_UMG_BW_IIUI_InspectItem_New:TrySwitchFocusClue(bIsLeft)
  local CurFocusClueID = self.InspectItemUISystem:GetCurFocusClueID()
  if not CurFocusClueID or not self.bIsShow then
    return
  end
  local index = -1
  for i, ClueID in pairs(self.CanFocusClueIDList) do
    if ClueID == CurFocusClueID then
      index = i
      break
    end
  end
  if index < 0 then
    return
  end
  if self.Timer_SwitchInterval:IsStart() then
    return
  end
  self.Timer_SwitchInterval:Start(false, self.TimeOfSwitchInterval)
  if bIsLeft then
    index = index - 1
  else
    index = index + 1
  end
  if self.CanFocusClueIDList[index] then
    _SP.Logger.Log("c_UMG_BW_IIUI_InspectItem_New:TrySwitchFocusClue", "index is", index, "ClueID is", self.CanFocusClueIDList[index])
    self.InspectItemUISystem:SetCurFocusClueID(self.CanFocusClueIDList[index])
  end
end

function c_UMG_BW_IIUI_InspectItem_New:DoNothing()
end

function c_UMG_BW_IIUI_InspectItem_New:EnableCheckCluePointVis()
  self.bCanCheckCluePointVis = true
end

function c_UMG_BW_IIUI_InspectItem_New:OnCollectAnimationFinished(ClueID)
  local ClueIndex = -1
  for index, Clue in pairs(self.ClueList) do
    if ClueID == Clue.ID then
      ClueIndex = index
      break
    end
  end
  if ClueIndex <= 0 then
    return
  end
  self.CollectedCount = self.CollectedCount + 1
  if self.CollectedCount == #self.ClueList then
    self:SetWidgetLuaBindingValue("Btn_Fininsh_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Txt_Info_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Toast_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.Btn_Fininsh_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:PlayAnimation("Button_In")
  end
end

function c_UMG_BW_IIUI_InspectItem_New:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_IIUI_InspectItem_New:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationList_Keyboard, OperationList_Gamepad = self.CaseInspectInputSystem:GetOperationTipList()
  OperationList_Gamepad[#OperationList_Gamepad + 1] = {DescID = 1080100027}
  Controller:SetOperationOnKeyboard(OperationList_Keyboard)
  Controller:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_BW_IIUI_InspectItem_New:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_IIUI_InspectItem_New:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == CurrentInputDevice and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A and self.CollectedCount == #self.ClueList then
    if not bIsTrigger then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    else
      _SP.AudioUtil.PlayAudioAt2DSync(14007)
      return true
    end
  end
  if self.CaseInspectInputSystem:CheckInput(bIsTrigger, UIInputEvent.InputLogicKey, 0, 0, UIInputEvent.AxisValue, UIInputEvent.NavInputKey) then
    return true
  end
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
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    end
  elseif 2 == CurrentInputDevice and bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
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

function c_UMG_BW_IIUI_InspectItem_New:BindEvent_Btn_Fininsh_ButtonClickedEvent()
  self.InspectItemUISystem:TryExitCurScene()
end

function c_UMG_BW_IIUI_InspectItem_New:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
  self.InspectItemUISystem:TryExitCurScene()
end

function c_UMG_BW_IIUI_InspectItem_New:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
  self.InspectItemUISystem:HideUI()
end

return c_UMG_BW_IIUI_InspectItem_New
