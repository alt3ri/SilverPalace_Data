local c_UMG_BigMap_Panel_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FloorCfgList = {}
local NewFloorIDList = {}

local function CompareFloorCfg(A, B)
  if A.FloorNum ~= B.FloorNum then
    return A.FloorNum > B.FloorNum
  end
  return A.ID < B.ID
end

function c_UMG_BigMap_Panel_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Progress_Map_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Map_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Wanted_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Chase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Wanted_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Key_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Key_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Key_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UMG_BigMap_Main = self.ViewModel:GetWidgetLuaObject("UMG_BigMap_Main")
  if self.UMG_BigMap_Main then
    self.MapView = self.UMG_BigMap_Main.WidgetBP.UMG_MapView
    self.MapViewMgr = self.UMG_BigMap_Main.MapViewMgr
  end
  self.IndoorModule = self:GetOtherSubModule("IndoorModule")
  self.MapUIModule = self:GetOtherSubModule("MapUISubModule")
  self.Popup = self:GetOtherSubModule("Popup")
  if self.ParentSubModule and self.ParentSubModule.SubSystems then
    self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  end
  self.HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.HuntModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Panel_New : HuntModule is nil")
  end
  self.AddAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "AddAlphaDelta")
  self.SubAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "SubAlphaDelta")
  self.LowLayerIsShow = true
  self.SliderInPlaying = false
  self.bIndoorShowing = false
  self.bLowLayerVisible = true
  self._LastZoomAlpha = nil
  if self.BigMapSys then
    self.BigMapSys.LowLayerOpenEvent:Bind(self, self.OpenLowLayer)
    self.BigMapSys.LowLayerCloseEvent:Bind(self, self.CloseLowLayer)
    self.BindID_BigMapUpdateZoom = self.BigMapSys.Delegate_UpdateZoom:Register(self, self.UpdateZoom)
  end
  if self.IndoorModule and self.IndoorModule.Delegate_UpdateMapZoom then
    self.BindID_UpdateMapZoom = self.IndoorModule.Delegate_UpdateMapZoom:Register(self, self.UpdateZoom)
  end
  self.CurrentFloorID = 0
  self.FloorIDList = {}
  self.BindID_FloorList = {}
  self.FloorListIsShow = false
  self.IsOpenFloorList = false
  if self.WidgetBP and self.WidgetBP.List_Floor and self.WidgetBP.List_Floor.BP_OnEntryInitialized then
    self.EntryInitializedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Floor.BP_OnEntryInitialized, self, self.OnFloorListEntryInitialized)
  end
  if self.WidgetBP and self.WidgetBP.List_Floor and self.WidgetBP.List_Floor.BP_OnEntryReleased then
    self.EntryReleasedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Floor.BP_OnEntryReleased, self, self.OnFloorListEntryReleased)
  end
  self:SetWidgetLuaBindingValue("Overlay_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_6_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:RefreshLowLayerVisibility(false)
  if self.MapUIModule then
    self.BindID_ShowIndoorTab = self.MapUIModule.Delegate_OnShowIndoorTab:Register(self, self.OnShowIndoorTab)
    self.BindID_HideIndoorTab = self.MapUIModule.Delegate_OnHideIndoorTab:Register(self, self.OnHideIndoorTab)
    self.BindID_ShowIndoor = self.MapUIModule.Delegate_OnShowIndoor:Register(self, self.OnShowIndoor)
    self.BindID_HideIndoor = self.MapUIModule.Delegate_OnHideIndoor:Register(self, self.OnHideIndoor)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BigMap_Panel_New:OnUnInitialize()
  if self.EntryInitializedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
    self.EntryInitializedBindID = nil
  end
  if self.EntryReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedBindID)
    self.EntryReleasedBindID = nil
  end
  self:ClearFloorListBindID()
  if self.IndoorModule and self.BindID_UpdateMapZoom then
    self.IndoorModule.Delegate_UpdateMapZoom:UnRegister(self.BindID_UpdateMapZoom)
    self.BindID_UpdateMapZoom = nil
  end
  if self.BigMapSys then
    self.BigMapSys.Delegate_UpdateZoom:UnRegister(self.BindID_BigMapUpdateZoom)
    self.BindID_BigMapUpdateZoom = nil
    self.BigMapSys.LowLayerOpenEvent:UnBind()
    self.BigMapSys.LowLayerCloseEvent:UnBind()
  end
  if self.MapUIModule then
    if self.BindID_ShowIndoorTab then
      self.MapUIModule.Delegate_OnShowIndoorTab:UnRegister(self.BindID_ShowIndoorTab)
      self.BindID_ShowIndoorTab = nil
    end
    if self.BindID_HideIndoorTab then
      self.MapUIModule.Delegate_OnHideIndoorTab:UnRegister(self.BindID_HideIndoorTab)
      self.BindID_HideIndoorTab = nil
    end
    if self.BindID_ShowIndoor then
      self.MapUIModule.Delegate_OnShowIndoor:UnRegister(self.BindID_ShowIndoor)
      self.BindID_ShowIndoor = nil
    end
    if self.BindID_HideIndoor then
      self.MapUIModule.Delegate_OnHideIndoor:UnRegister(self.BindID_HideIndoor)
      self.BindID_HideIndoor = nil
    end
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Panel_New:OnShow()
  self._LastZoomAlpha = nil
  self:OnShowWanted()
  self:SetWidgetLuaBindingLocalizedText("Txt_Key_2_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("Txt_Key_3_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("Txt_Key_1_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Txt_Key_Text", 1000001020)
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  self:PlayAnimation("Slider_In")
end

function c_UMG_BigMap_Panel_New:OnHidden()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_BigMap_Panel_New:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self.WidgetBinding.Txt_Key_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Txt_Key_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Setting_OnClicked()
  if not self.ViewModel or not self.ViewModel.OpenWidget then
    return
  end
  self.ViewModel:OpenWidget("UMG_BigMap_Air_Duct_Panel")
end

function c_UMG_BigMap_Panel_New:OnGamepadMenu()
  self:BindEvent_Btn_Setting_OnClicked()
end

function c_UMG_BigMap_Panel_New:ClearFloorListBindID()
  if not self.BindID_FloorList then
    return
  end
  for EntryID, BindIDList in pairs(self.BindID_FloorList) do
    if BindIDList then
      for _, BindID in ipairs(BindIDList) do
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
    self.BindID_FloorList[EntryID] = nil
  end
  self.BindID_FloorList = {}
end

function c_UMG_BigMap_Panel_New:CloseTagList()
  if self.BigMapSys and self.BigMapSys.CloseTagList then
    self.BigMapSys:CloseTagList()
  end
end

function c_UMG_BigMap_Panel_New:Btn_WorldMap_OnButtonClicked()
  if self.Popup and self.Popup.ShowToastWidgetByID then
    self.Popup:ShowToastWidgetByID(1010500006)
  end
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Add_OnClicked()
  self:DoAddAlphaDelta(self.AddAlphaDelta)
end

function c_UMG_BigMap_Panel_New:DoAddAlphaDelta(Delta)
  self:CloseTagList()
  if self.MapView and self.MapView.IsInTween and self.MapView:IsInTween() then
    return
  end
  Delta = Delta or 0.8
  local ViewPos = self.UMG_BigMap_Main and self.UMG_BigMap_Main.ViewPos
  if not (ViewPos and self.MapView) or not self.MapView.WidgetPosToMapLocation then
    return
  end
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:DoZoomInOut(Delta, Location)
  self:UpdateZoom()
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Minus_OnClicked()
  self:DoMinusAlphaDelta(self.SubAlphaDelta)
end

function c_UMG_BigMap_Panel_New:DoMinusAlphaDelta(Delta)
  self:CloseTagList()
  if self.MapView and self.MapView.IsInTween and self.MapView:IsInTween() then
    return
  end
  Delta = Delta and -Delta or -0.8
  local ViewPos = self.UMG_BigMap_Main and self.UMG_BigMap_Main.ViewPos
  if not (ViewPos and self.MapView) or not self.MapView.WidgetPosToMapLocation then
    return
  end
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:DoZoomInOut(Delta, Location)
  self:UpdateZoom()
end

function c_UMG_BigMap_Panel_New:BindEvent_Slider_Map_OnValueChanged(fValue)
  if not (self.MapView and self.MapView.GetAlpha) or not self.MapView.SetAlphaAtLocation then
    return
  end
  if math.abs(fValue - self.MapView:GetAlpha()) < 1.0E-5 then
    return
  end
  self:CloseTagList()
  local ViewPos = self.UMG_BigMap_Main and self.UMG_BigMap_Main.ViewPos
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:SetAlphaAtLocation(fValue, Location)
  self:SetWidgetLuaBindingValue("Progress_Map_Percent", self.MapView:GetAlpha())
  self:SetWidgetLuaBindingValue("Slider_Map_Value", self.MapView:GetAlpha())
end

function c_UMG_BigMap_Panel_New:UpdateZoom()
  if not self.MapView or not self.MapView.GetAlpha then
    return
  end
  local Alpha = self.MapView:GetAlpha()
  self:SetWidgetLuaBindingValue("Progress_Map_Percent", Alpha)
  self:SetWidgetLuaBindingValue("Slider_Map_Value", Alpha)
  if self._LastZoomAlpha == nil then
    self._LastZoomAlpha = Alpha
  end
  if not self.MapView:IsInTween() then
    if Alpha > self._LastZoomAlpha then
      _SP.AudioUtil.PlayAudioAt2DSync(14004)
    elseif Alpha < self._LastZoomAlpha then
      _SP.AudioUtil.PlayAudioAt2DSync(14002)
    end
  end
  self._LastZoomAlpha = Alpha
end

function c_UMG_BigMap_Panel_New:RefreshLowLayerVisibility(bPlayAnim)
  local bShouldShow = self.LowLayerIsShow and not self.bIndoorShowing
  local bCurShow = self.bLowLayerVisible == true
  if bShouldShow == bCurShow then
    return
  end
  if bShouldShow then
    self:SetWidgetLuaBindingValue("Overlay_6_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.bLowLayerVisible = true
    if bPlayAnim then
      self.SliderInPlaying = true
      self:PlayAnimation("Slider_In")
    end
    self:SetWidgetLuaBindingValue("Overlay_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    if bPlayAnim and bCurShow then
      self.SliderInPlaying = true
      self:PlayAnimation("Slider_Out")
    else
      self:SetWidgetLuaBindingValue("Overlay_6_Visibility", UE.ESlateVisibility.Collapsed)
      self.bLowLayerVisible = false
    end
    self:SetWidgetLuaBindingValue("Overlay_3_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:OpenLowLayer()
  self.LowLayerIsShow = true
  if self.IsOpenFloorList then
    self:OpenFloorList()
    self.IsOpenFloorList = false
  end
  if self.bIndoorShowing then
    self:RefreshLowLayerVisibility(false)
    return
  end
  if self.SliderInPlaying then
    self:RefreshLowLayerVisibility(false)
    return
  end
  self:RefreshLowLayerVisibility(true)
end

function c_UMG_BigMap_Panel_New:CloseLowLayer()
  self.LowLayerIsShow = false
  if self.bIndoorShowing then
    if not self.FloorListIsShow then
      self:OpenFloorList()
    end
  elseif self.FloorListIsShow then
    self.IsOpenFloorList = true
    self:CloseFloorList()
  end
  if self.SliderInPlaying then
    self.SliderInPlaying = false
    self.bLowLayerVisible = false
    self:SetWidgetLuaBindingValue("Overlay_6_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:RefreshLowLayerVisibility(true)
end

function c_UMG_BigMap_Panel_New:Slider_In_OnAnimationEnd()
  self.SliderInPlaying = false
end

function c_UMG_BigMap_Panel_New:Slider_Out_OnAnimationEnd()
  self.SliderInPlaying = false
  self:SetWidgetLuaBindingValue("Overlay_6_Visibility", UE.ESlateVisibility.Collapsed)
  self.bLowLayerVisible = false
end

function c_UMG_BigMap_Panel_New:RefreshFloorList(TabIndoorIDList)
  local CurrentFloorID = self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() or 0
  _SP.SPUtil.ResetTable(FloorCfgList)
  _SP.SPUtil.ResetTable(NewFloorIDList)
  for _, IndoorID in ipairs(TabIndoorIDList) do
    local IndoorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IndoorTable, IndoorID)
    if IndoorCfg then
      for _, FloorID in ipairs(IndoorCfg.FloorIDList) do
        FloorCfgList[#FloorCfgList + 1] = self.IndoorModule:GetFloorCfg(FloorID)
      end
    end
  end
  table.sort(FloorCfgList, CompareFloorCfg)
  local GroundIndex
  for Index, FloorCfg in ipairs(FloorCfgList) do
    NewFloorIDList[Index] = FloorCfg.ID
    if not GroundIndex and FloorCfg.FloorNum < 0 then
      GroundIndex = Index
    end
  end
  if #TabIndoorIDList > 0 then
    table.insert(NewFloorIDList, GroundIndex or #NewFloorIDList + 1, 0)
  end
  local bSameFloorList = #NewFloorIDList == #self.FloorIDList
  if bSameFloorList then
    for Index, FloorID in ipairs(NewFloorIDList) do
      if FloorID ~= self.FloorIDList[Index] then
        bSameFloorList = false
        break
      end
    end
  end
  if bSameFloorList then
    if self.CurrentFloorID ~= CurrentFloorID then
      self:SwitchFloorSelection(CurrentFloorID)
      self.CurrentFloorID = CurrentFloorID
    end
    return
  end
  self.CurrentFloorID = CurrentFloorID
  self:ClearFloorListBindID()
  _SP.SPUtil.ResetTable(self.FloorIDList)
  for Index, FloorID in ipairs(NewFloorIDList) do
    self.FloorIDList[Index] = FloorID
  end
  self.WidgetBP.List_Floor:BP_SetListItems(#self.FloorIDList)
end

function c_UMG_BigMap_Panel_New:OnFloorListEntryInitialized(DelegateID, EntryID, EntryWidget)
  if not EntryWidget or not EntryWidget.Btn_Floor then
    return
  end
  if self.BindID_FloorList[EntryID] then
    for _, BindID in ipairs(self.BindID_FloorList[EntryID]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
  end
  self.BindID_FloorList[EntryID] = {}
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_Floor.OnClicked, self, self.OnFloorListButtonClicked, EntryID, EntryWidget)
  self.BindID_FloorList[EntryID][#self.BindID_FloorList[EntryID] + 1] = BindID
  BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_Floor.OnHovered, self, self.OnFloorListHover, EntryID, EntryWidget)
  self.BindID_FloorList[EntryID][#self.BindID_FloorList[EntryID] + 1] = BindID
  BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_Floor.OnUnhovered, self, self.OnFloorListUnhover, EntryID, EntryWidget)
  self.BindID_FloorList[EntryID][#self.BindID_FloorList[EntryID] + 1] = BindID
  local FloorID = self.FloorIDList[EntryID + 1] or 0
  local PlayerFloorID = self.IndoorModule and self.IndoorModule.GetCurrentFloorID and (self.IndoorModule:GetCurrentFloorID() or 0) or 0
  if EntryWidget.WidgetSwitcher_1 then
    if PlayerFloorID == FloorID then
      EntryWidget.WidgetSwitcher_1:SetActiveWidgetIndex(2)
    elseif 0 == FloorID then
      EntryWidget.WidgetSwitcher_1:SetActiveWidgetIndex(1)
    else
      EntryWidget.WidgetSwitcher_1:SetActiveWidgetIndex(0)
    end
  end
  if EntryWidget.Panel_Hover then
    EntryWidget.Panel_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local bSelected = FloorID == self.CurrentFloorID
  if EntryWidget.WidgetSwitcher_0 then
    EntryWidget.WidgetSwitcher_0:SetActiveWidgetIndex(bSelected and 1 or 0)
  end
  if EntryWidget.Img_Arrow then
    EntryWidget.Img_Arrow:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if EntryWidget.Panel_Select_Txt then
    EntryWidget.Panel_Select_Txt:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if not bSelected then
    EntryWidget:PlayAnimation(EntryWidget.ResetSelect, 0, 1, UE.EUMGSequencePlayMode.Forward)
  else
    EntryWidget:PlayAnimation(EntryWidget.Select, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
  if 0 == FloorID then
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(1010500151)
    if EntryWidget.Txt_Unlocked then
      EntryWidget.Txt_Unlocked:SetText(Text)
    end
    if EntryWidget.Txt_Unlocked_1 then
      EntryWidget.Txt_Unlocked_1:SetText(Text)
    end
    return
  end
  local FloorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FloorTable, FloorID)
  if not FloorCfg then
    return
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(FloorCfg.NameID)
  if EntryWidget.Txt_Unlocked then
    EntryWidget.Txt_Unlocked:SetText(Text)
  end
  if EntryWidget.Txt_Unlocked_1 then
    EntryWidget.Txt_Unlocked_1:SetText(Text)
  end
end

function c_UMG_BigMap_Panel_New:OnFloorListEntryReleased(DelegateID, EntryID, EntryWidget)
  if not self.BindID_FloorList or not self.BindID_FloorList[EntryID] then
    return
  end
  for _, BindID in ipairs(self.BindID_FloorList[EntryID]) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.BindID_FloorList[EntryID] = nil
end

function c_UMG_BigMap_Panel_New:OnFloorListButtonClicked(DelegateID, EntryID, EntryWidget)
  if EntryWidget and EntryWidget.Panel_Hover then
    EntryWidget.Panel_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local FloorID = self.FloorIDList[EntryID + 1] or 0
  self:SwitchFloorSelection(FloorID)
  if not self.MapViewMgr or not self.MapViewMgr.IndoorUIMgr then
    return
  end
  if 0 == FloorID then
    self.MapViewMgr.IndoorUIMgr:LeaveIndoor(true)
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14059)
  local IndoorID = self.IndoorModule:GetIndoorIDByFloorID(FloorID)
  self.MapViewMgr.IndoorUIMgr:OnSelectFloor(IndoorID, FloorID)
end

function c_UMG_BigMap_Panel_New:OnFloorListHover(DelegateID, EntryID, EntryWidget)
  local FloorID = self.FloorIDList[EntryID + 1] or 0
  if FloorID == self.CurrentFloorID then
    return
  end
  if EntryWidget and EntryWidget.Panel_Hover then
    EntryWidget.Panel_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BigMap_Panel_New:OnFloorListUnhover(DelegateID, EntryID, EntryWidget)
  if EntryWidget and EntryWidget.Panel_Hover then
    EntryWidget.Panel_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:SwitchFloorSelection(SelectFloorID)
  if not self.WidgetBP or not self.WidgetBP.List_Floor then
    return
  end
  local ItemsNum = self.WidgetBP.List_Floor:GetListItems()
  local PrevSelectedWidget, CurrSelectedWidget
  local PrevSelectedFloorID = self.CurrentFloorID
  for i = 0, ItemsNum - 1 do
    local Widget = self.WidgetBP.List_Floor:GetEntryWidgetFromItem(i)
    if Widget then
      local FloorID = self.FloorIDList[i + 1] or 0
      local bSelected = FloorID == SelectFloorID
      if FloorID == PrevSelectedFloorID then
        PrevSelectedWidget = Widget
      end
      if bSelected then
        CurrSelectedWidget = Widget
      end
      if Widget.WidgetSwitcher_0 then
        Widget.WidgetSwitcher_0:SetActiveWidgetIndex(bSelected and 1 or 0)
      end
      if Widget.Img_Arrow then
        Widget.Img_Arrow:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      if Widget.Panel_Select_Txt then
        Widget.Panel_Select_Txt:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      if Widget.Panel_Hover and bSelected then
        Widget.Panel_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  if PrevSelectedFloorID ~= SelectFloorID and PrevSelectedWidget and PrevSelectedWidget.Select then
    PrevSelectedWidget:PlayAnimation(PrevSelectedWidget.Select, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  if PrevSelectedFloorID ~= SelectFloorID and CurrSelectedWidget and CurrSelectedWidget.Select then
    CurrSelectedWidget:PlayAnimation(CurrSelectedWidget.Select, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
  if PrevSelectedFloorID ~= SelectFloorID and CurrSelectedWidget and CurrSelectedWidget.Click then
    CurrSelectedWidget:PlayAnimation(CurrSelectedWidget.Click, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
  self.CurrentFloorID = SelectFloorID
end

function c_UMG_BigMap_Panel_New:OnShowIndoorTab(TabIndoorIDList)
  self:SetWidgetLuaBindingValue("Overlay_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:RefreshFloorList(TabIndoorIDList)
  if not self.FloorListIsShow then
    self:OpenFloorList()
  end
end

function c_UMG_BigMap_Panel_New:OnHideIndoorTab()
  self:CloseFloorList()
end

function c_UMG_BigMap_Panel_New:OnShowIndoor(IndoorID, FloorID)
  self.bIndoorShowing = true
  if self.BigMapSys and self.BigMapSys.LowLayerCloseEvent then
    self.BigMapSys.LowLayerCloseEvent:ExecuteIfBind()
  end
  self:SwitchFloorSelection(FloorID or 0)
  if self.MapViewMgr and self.MapViewMgr.SetIndoorMaskVisible then
    self.MapViewMgr:SetIndoorMaskVisible(true)
  end
  if self.ViewModel then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorNameVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local IndoorName = ""
    local FloorName = ""
    local IndoorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IndoorTable, IndoorID)
    if IndoorCfg and IndoorCfg.NameID then
      IndoorName = _SP.MultiLanguageManager:GetLanguageTransData(IndoorCfg.NameID) or ""
    end
    local FloorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FloorTable, FloorID or 0)
    if FloorCfg and FloorCfg.NameID then
      FloorName = _SP.MultiLanguageManager:GetLanguageTransData(FloorCfg.NameID) or ""
    end
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorName", IndoorName .. "-" .. FloorName)
  end
end

function c_UMG_BigMap_Panel_New:OnHideIndoor(TabIndoorIDList)
  self:RefreshFloorList(TabIndoorIDList)
  if self.MapViewMgr and self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() then
    return
  end
  self.bIndoorShowing = false
  if self.BigMapSys and self.BigMapSys.LowLayerOpenEvent then
    self.BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
  else
    self:RefreshLowLayerVisibility(false)
  end
  if self.MapViewMgr and self.MapViewMgr.SetIndoorMaskVisible then
    self.MapViewMgr:SetIndoorMaskVisible(false)
  end
  self:SwitchFloorSelection(0)
  if self.ViewModel then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorNameVisibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:OpenFloorList()
  if self.FloorListIsShow then
    return
  end
  self.FloorListIsShow = true
  self:SetWidgetLuaBindingValue("Overlay_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayAnimation("Floor_In")
end

function c_UMG_BigMap_Panel_New:CloseFloorList()
  if not self.FloorListIsShow then
    return
  end
  self.FloorListIsShow = false
  self:PlayAnimation("Floor_Out")
end

function c_UMG_BigMap_Panel_New:Floor_Out_OnAnimationEnd()
  if not self.FloorListIsShow then
    self:SetWidgetLuaBindingValue("Overlay_1_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:SelectFloor(bUp)
  if not (self.FloorListIsShow and self.MapViewMgr) or not self.MapViewMgr.IndoorUIMgr then
    return
  end
  local Num = #self.FloorIDList
  if 0 == Num then
    return
  end
  local Index = Num
  local CurFloor = self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() or 0
  for I = 1, Num do
    if self.FloorIDList[I] == CurFloor then
      Index = I
      break
    end
  end
  if bUp then
    if 1 == Index then
      return
    end
    Index = math.max(1, Index - 1)
  else
    if Index == Num then
      return
    end
    Index = math.min(Num, Index + 1)
  end
  local NextFloorID = self.FloorIDList[Index]
  if 0 == NextFloorID then
    self.MapViewMgr.IndoorUIMgr:LeaveIndoor(true)
  else
    local IndoorID = self.IndoorModule:GetIndoorIDByFloorID(NextFloorID)
    self.MapViewMgr.IndoorUIMgr:OnSelectFloor(IndoorID, NextFloorID)
  end
end

function c_UMG_BigMap_Panel_New:OnShowWanted()
  local ActiveHunt = self.HuntModule and self.HuntModule:GetCurrentHuntObject()
  if ActiveHunt and not ActiveHunt:IsCompleted() then
    self:SetWidgetLuaBindingValue("Overlay_Wanted_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Wanted_In)
    self:UpdateWanted(ActiveHunt)
  else
    self:SetWidgetLuaBindingValue("Overlay_Wanted_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:UpdateWanted(ActiveHunt)
  local HuntID = ActiveHunt:GetHuntID()
  local CHuntData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
  local PHuntData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, HuntID)
  if not CHuntData or not PHuntData then
    _SP.Logger.LogCfgError("P_HuntTable", HuntID, nil, "c_UMG_BigMap_Panel_New:UpdateWanted - CHuntData or PHuntData is nil")
    return
  end
  local BossWidget = self.WidgetBP.Boss
  BossWidget.SW_State:SetActiveWidgetIndex(0)
  BossWidget.WidgetSwitcher_Refreshable:SetActiveWidgetIndex(0)
  BossWidget.CanvasPanel_BillboardLight:SetVisibility(UE.ESlateVisibility.Collapsed)
  BossWidget.WidgetSwitcher_Wanted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  BossWidget.Overlay_Name:SetVisibility(UE.ESlateVisibility.Collapsed)
  BossWidget.Img_Decoration:SetVisibility(UE.ESlateVisibility.Collapsed)
  BossWidget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  local IconPath = CHuntData.HuntIconPath or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, BossWidget, "Icon_CharArtBg")
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, BossWidget, "Icon_CharArt_NotAccepted")
  local Quality = PHuntData.Difficulty or 1
  local QualityIconPath = BossWidget.QualityIconPathMap[Quality] or ""
  self.IconLoader:LoadIcon(QualityIconPath, self, self.OnLoadIcon, BossWidget, "Img_Level")
  BossWidget.WidgetSwitcher_Wanted:SetActiveWidgetIndex(3 - Quality)
  local current_index, count, _, _ = ActiveHunt:GetStageProgress()
  local IsCompleted = ActiveHunt:IsCurStageCompleted()
  local HadCompletedIndex = IsCompleted and current_index or current_index - 1
  self:SetWidgetLuaBindingValue("Text_Progress_Text", HadCompletedIndex .. "/" .. count)
  local textId = 1831100011
  if not IsCompleted then
    textId = 1831100010
  elseif current_index == count then
    textId = 1831100027
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Chase_Text", textId)
  local NameID = CHuntData.NameID or 0
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", NameID)
  self:SetWidgetLuaBindingLocalizedText("Wanted_InputPrompt_Txt_Key_Text", 1000001010)
  if CHuntData.DecorationIsShow and (1 == CHuntData.DecorationIsShow or CHuntData.DecorationIsShow == true) then
    BossWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    BossWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Panel_New:OnLoadIcon(TargetTexture, Widget, WidgetName)
  if not TargetTexture then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  end
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Wanted_OnClicked()
  if self.HuntModule then
    local HuntSource = self.HuntModule.OpenDetectiveHandbookSource
    self.HuntModule:OpenDetectiveHandbook(HuntSource.MapStateBtn)
  end
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Wanted_OnHovered()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Wanted_Hover)
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Wanted_OnUnhovered()
  self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Wanted_Hover)
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Wanted_OnPressed()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Wanted_Pressed)
end

function c_UMG_BigMap_Panel_New:BindEvent_Btn_Wanted_OnReleased()
  self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Wanted_Pressed)
end

return c_UMG_BigMap_Panel_New
