local c_UMG_RegionalExplorationDetail_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalExplorationDetail_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetVMDefaultValue()
  self.UISystem = self.ParentSubModule.SubSystems.RegionalExplorationDetailUISystem
  self.POIListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.POIListDelayShow, 0.02)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_RegionalExplorationDetail_Popup:SetVMDefaultValue()
end

function c_UMG_RegionalExplorationDetail_Popup:OnUnInitialize()
  if self.POIListAnimController then
    self.POIListAnimController:OnDestruct()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnShow()
  self:InitListBind()
  self.POIOnClickedBind = {}
  self.POIButtonBind = {}
  self.POIListAnimController:OnShow()
  self:InitPOIListInfo()
  self:AddOperation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_RegionalExplorationDetail_Popup:OnHidden()
  self:RemoveOperation()
  self.POIListAnimController:OnHidden()
  self:ClearListPOIBind()
  self:ClearListBind()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_RegionalExplorationDetail_Popup:InitPOIListInfo()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", self.UISystem:GetPOINameID())
  self.ListPOISecequence = self.UISystem:GetSubRegionTotalSecequenceByCurType()
  self.ListPOIBtn:BP_SetListItems(#self.ListPOISecequence)
  self.POIListAnimController:BeginTick(#self.ListPOISecequence)
end

function c_UMG_RegionalExplorationDetail_Popup:InitListBind()
  self.ListPOIBtn = self.WidgetBP.List_Area
  self.ListPOIHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListPOIBtn.BP_OnEntryInitialized, self, self.OnListPOIEntryInitialized)
  self.ListPOIReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListPOIBtn.BP_OnEntryReleased, self, self.OnListPOIEntryReleased)
  if self.ListPOIBtn.BP_OnListInitFinished then
    self.ListPOIFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.ListPOIBtn.BP_OnListInitFinished, self, self.OnListPOIEntryFinished)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:ClearListPOIBind()
  for k, v in pairs(self.POIOnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.POIOnClickedBind = {}
  for k, v in pairs(self.POIButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnReleased)
  end
  self.POIButtonBind = {}
end

function c_UMG_RegionalExplorationDetail_Popup:ClearListBind()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIReleasedHandle)
  if self.ListPOIFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIFinishedHandle)
    self.ListPOIFinishedHandle = nil
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnListPOIEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    Index = Index + 1
    local sequenceID = self.ListPOISecequence[Index]
    local sequenceUITable = self.UISystem:GetRegionSequenceUITable(sequenceID)
    if not sequenceUITable then
      _SP.Logger.LogError("c_UMG_RegionalExplorationDetail_Popup:OnListPOIEntryInitialized with sequenceID: " .. sequenceID .. " not found")
      return
    end
    local POINameID = sequenceUITable.SequenceName
    local POINameStr = _SP.MultiLanguageManager:GetLanguageTransData(POINameID)
    Widget.Txt_AttributeName:SetText(POINameStr)
    local SecequenceTableData = self.UISystem:GetRegionSequenceTable(sequenceID)
    local POIInfo = self.UISystem:GetSinglePOIDetailInfo(self.UISystem.curPOIType)
    local SequenceData = POIInfo and POIInfo.POIData and POIInfo.POIData.SecquenceData and POIInfo.POIData.SecquenceData[sequenceID] or {
      ParamNum = 0,
      NeedNum = SecequenceTableData.ParamNum,
      IsCompleted = false
    }
    local numStr = table.concat({
      tostring(SequenceData.ParamNum),
      "/",
      tostring(SequenceData.NeedNum)
    })
    Widget.Txt_Value:SetText(numStr)
    if SequenceData.IsCompleted then
      Widget.Txt_Value:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Get:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Txt_Value:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local help = Widget.SizeBox_Help
    if help and help.SetVisibility then
      if sequenceUITable.DropID then
        help:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        help:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    local bHas, IconPath = false, ""
    if SecequenceTableData.Icon then
      bHas, IconPath = self.UISystem:ConcatIconPath(SecequenceTableData.Icon, "navi")
    else
      bHas, IconPath = self.UISystem:ConcatIconPath(self.UISystem:GetPOIInfo(self.UISystem.curPOIType).tableData.RegistTypeIcon, "icon")
    end
    if bHas then
      self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListPOIBtn, Index, "Img_Icon")
    end
    if self.POIOnClickedBind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIOnClickedBind[Index])
    end
    self.POIOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnPOIBtnClicked(Index, sequenceUITable.DropID)
    end)
    if 3 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      if self.POIButtonBind[Index] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnHovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnUnhovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnPressed)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnReleased)
      end
      self.POIButtonBind[Index] = {}
      self.POIButtonBind[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, function()
        self:OnPOIHovered(Index, Widget, true)
      end)
      self.POIButtonBind[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, function()
        self:OnPOIHovered(Index, Widget, false)
      end)
      self.POIButtonBind[Index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, function()
        self:OnPOIHPressed(Index, Widget, true)
      end)
      self.POIButtonBind[Index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, function()
        self:OnPOIHPressed(Index, Widget, false)
      end)
    end
    if self.POIListAnimController:CheckIsFirstIn(Index) then
      Widget:SetRenderOpacity(0)
    else
      Widget:SetRenderOpacity(1)
    end
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_RegionalExplorationDetail_Popup:OnPOIBtnClicked(POIIndex, DropID)
  if DropID then
    self.UISystem:ShowDropDetail(DropID)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnPOIHovered(Index, widget, bHovered)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  
  local function SetEntryVisible(name, bVisible)
    local child = widget and widget[name]
    if not child or not child.SetVisibility then
      return
    end
    if bVisible then
      child:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      child:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  
  if bHovered then
    SetEntryVisible("Img_Hover", true)
    SetEntryVisible("Img_Refresh_Help_N", false)
    SetEntryVisible("Img_Refresh_Help_H", true)
  else
    SetEntryVisible("Img_Hover", false)
    SetEntryVisible("Img_Refresh_Help_N", true)
    SetEntryVisible("Img_Refresh_Help_H", false)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnPOIHPressed(Index, widget, bPressed)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bPressed then
    widget.CanvasPanel_Root:SetRenderOpacity(0.6)
  else
    widget.CanvasPanel_Root:SetRenderOpacity(1)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnListPOIEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.POIOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIOnClickedBind[Index])
    self.POIOnClickedBind[Index] = nil
  end
  if self.POIButtonBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnReleased)
    self.POIButtonBind[Index] = nil
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnListPOIEntryFinished()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.ListPOIBtn:BP_SetSelectedItem(0)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnExitKeyExecute()
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_RegionalExplorationDetail_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute()
end

function c_UMG_RegionalExplorationDetail_Popup:Btn_Close_OnButtonClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RegionalExplorationDetail_Popup:POIListDelayShow(Index)
  local curWidget = self.ListPOIBtn:GetEntryWidgetFromItem(Index - 1)
  if curWidget then
    curWidget:SetRenderOpacity(1)
    curWidget:PlayAnimation(curWidget.List_In)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnInputDeviceChanged(InputDeviceType)
  local bGamepad = 2 == InputDeviceType
  local Visibility = bGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("KeyTipsVisi", Visibility)
  local KeyTips = self.WidgetBP and self.WidgetBP.HandleKey_Btn
  if KeyTips and KeyTips.SetVisibility then
    KeyTips:SetVisibility(Visibility)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_RegionalExplorationDetail_Popup:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local Root = self.WidgetBP and self.WidgetBP.Overlay_Setting
  if Root and Root.AddChild then
    local OverlaySlot = Root:AddChild(Controller.WidgetBP)
    if OverlaySlot then
      OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
      OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    end
  end
  local OperationListGamepad = {
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_RegionalExplorationDetail_Popup:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_RegionalExplorationDetail_Popup
