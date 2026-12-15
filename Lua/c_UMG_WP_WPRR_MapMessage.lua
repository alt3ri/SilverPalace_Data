local c_UMG_WP_WPRR_MapMessage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_MapMessage:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Zoom0 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Zoom = _SP.CommonDefine.WidgetLuaBindingType.float,
    CurStepStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StepCountStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Schedule = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MapSubModule = self:GetOtherSubModule("WantedMap")
  self.UMG_WP_WPRR_Map = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRR_Map")
  self.MapView = self.UMG_WP_WPRR_Map.WidgetBP.UMG_MapView
  self.MapViewMgr = self.UMG_WP_WPRR_Map.MapViewMgr
  self.AddAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "AddAlphaDelta")
  self.SubAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "SubAlphaDelta")
  self.MapEventTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterMapEventIcon)
  self.MapIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapIconTable)
  self.MapEventList = {}
  for _, Event in pairs(self.MapEventTable) do
    if Event.bShowSide then
      self.MapEventList[#self.MapEventList + 1] = Event
    end
  end
  table.sort(self.MapEventList, function(a, b)
    return a.ShowOrder > b.ShowOrder
  end)
  self.MapLegendHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_MapLegend.BP_OnEntryInitialized, self, self.OnMapLegendInitialized)
  self.WidgetBP.UniFallView_MapLegend:BP_SetListItems(#self.MapEventList)
  self.StepItemHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_StepItem.BP_OnEntryInitialized, self, self.OnStepItemInitialized)
  self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  self.SelectStepIndex = -1
  self.BindTable = {}
  self.FlowData = self.BigMapSys:GetFlowData()
  self.EntryList = {}
  for i = 1, self.FlowData.TotalStepCount do
    self.EntryList[#self.EntryList + 1] = 0
    if i ~= self.FlowData.TotalStepCount then
      self.EntryList[#self.EntryList + 1] = 1
    end
  end
  self.WidgetBP.List_StepItem:SetEntryList(self.EntryList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_WP_WPRR_MapMessage:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MapLegendHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.StepItemHandle)
  self:ClearBindTable()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WP_WPRR_MapMessage:OnShow()
  self.FlowData = self.BigMapSys:GetFlowData()
  self:SetWidgetLuaBindingValue("CurStepStr", tostring(self.FlowData.CurStep))
  self:SetWidgetLuaBindingValue("StepCountStr", "/" .. tostring(self.FlowData.TotalStepCount))
  self:SetWidgetLuaBindingLocalizedText("Schedule", 1910000023)
  self.WidgetBP.List_StepItem:SetEntryList(self.EntryList)
  self:PlayAnimation("Common_In")
  self.TagDelegateBindID = self.BigMapSys.MapViewMgr.TagDelegate:Register(self, self.TagClick)
  self.TrackTagDelegateBindID = self.BigMapSys.MapViewMgr.TrackTagDelegate:Register(self, self.TagClick)
  self.WidgetBP.List_StepItem:BP_ScrollItemIntoView(self:StepToIndex(self.FlowData.CurStep))
  self:UpdateZoom()
end

function c_UMG_WP_WPRR_MapMessage:OnHidden()
  self.BigMapSys.MapViewMgr.TagDelegate:UnRegister(self.TagDelegateBindID)
  self.BigMapSys.MapViewMgr.TrackTagDelegate:UnRegister(self.TrackTagDelegateBindID)
end

function c_UMG_WP_WPRR_MapMessage:ClearBindTable()
  for i, v in ipairs(self.BindTable) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTable = {}
end

function c_UMG_WP_WPRR_MapMessage:TagClick(ID, TagWidget, TagType, TagID)
  local Step = self.BigMapSys:GetStepByEventID(TagID)
  if Step then
    self:ProcessSelectSetByIndex(Step)
  end
end

function c_UMG_WP_WPRR_MapMessage:IndexToStep(index)
  return math.floor((index + 1) / 2) + 1
end

function c_UMG_WP_WPRR_MapMessage:StepToIndex(step)
  return (step - 1) * 2
end

function c_UMG_WP_WPRR_MapMessage:OnMapLegendInitialized(delegateID, index, widget)
  local Event = self.MapEventList[index + 1]
  if not Event then
    return
  end
  local IconCfg = self.MapIconTable[Event.Normal_IconID]
  self.IconLoader:LoadIcon(IconCfg.TopIconPath, self, self.OnLoadIcon, widget, "Img_Icon", "BigWorld")
  widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Event.TextID))
  if index + 1 == #self.MapEventList then
    widget.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_WPRR_MapMessage:OnStepItemInitialized(delegateID, index, widget)
  local Step = self.FlowData.StepList[self:IndexToStep(index)]
  if not Step then
    return
  end
  if 0 == (index + 1) % 2 then
    local Color
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_None then
      Color = widget.Schedule_Line[2]
    else
      Color = widget.Schedule_Line[1]
    end
    widget.Img_Line:SetColorAndOpacity(Color)
  else
    widget.Text_Number:SetText(string.format("%02d", Step.Step))
    local Event = self.MapEventTable[Step.DisplayEventType]
    if Event then
      self.IconLoader:LoadIcon(Event.Step_IconPath, self, self.OnLoadIcon, widget, "Img_Icon", "BigWorld")
    end
    local Color
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_None then
      Color = widget.Schedule_Icon[1]
    elseif Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_START then
      Color = widget.Schedule_Icon[2]
    elseif Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_SELECT_EVENT then
      Color = widget.Schedule_Icon[2]
    elseif Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_TASK_FINISHED then
      Color = widget.Schedule_Icon[3]
    elseif Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_AWARD_FINISHED then
      Color = widget.Schedule_Icon[3]
    end
    widget.Img_Icon:SetColorAndOpacity(Color)
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_None then
      widget.Img_NotStart:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      widget.Img_NotStart:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_START then
      widget.Cavans_Currently:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      widget.Cavans_Currently:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_None or Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_START then
      widget.Img_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      widget.Img_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_AWARD_FINISHED then
      widget.Img_Completed:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      widget.Img_Completed:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.BindTable[widget] then
      for i, v in ipairs(self.BindTable[widget]) do
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
      end
    end
    self.BindTable[widget] = {}
    self.BindTable[widget][#self.BindTable[widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Select.OnClicked, self, self.OnStepSelect, Step)
    self.BindTable[widget][#self.BindTable[widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Select.OnHovered, self, self.OnStepHovered, widget)
    self.BindTable[widget][#self.BindTable[widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Select.OnUnhovered, self, self.OnStepUnhovered, widget)
    widget.CanvasPanel_Selectd:SetVisibility(UE.ESlateVisibility.Collapsed)
    if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_START or Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_SELECT_EVENT then
      self:OnStepSelect(_, Step)
    end
  end
end

function c_UMG_WP_WPRR_MapMessage:OnStepSelect(_, Step)
  local index = Step.Step
  if self.SelectStepIndex == index then
    return
  end
  if Step.Status == self.MapSubModule.SubModuleConfig.WantedStepStatus.ENM_None then
    return
  end
  self:ProcessSelectSetByIndex(index)
end

function c_UMG_WP_WPRR_MapMessage:ProcessSelectSetByIndex(index)
  self:SelectStep(index)
  self.BigMapSys:ClearCurrentSelectTags()
  local EventTable = self.BigMapSys:GetEventTableByStep(index)
  if EventTable then
    for _, Event in pairs(EventTable) do
      self.BigMapSys:EventTagClick(Event.EventID)
    end
  end
end

function c_UMG_WP_WPRR_MapMessage:SelectStep(index)
  if -1 ~= self.SelectStepIndex then
    local OldWidget = self.WidgetBP.List_StepItem:GetEntryWidgetFromItem(self:StepToIndex(self.SelectStepIndex))
    if OldWidget then
      OldWidget:PlayAnimation(OldWidget.Select_In, 0, 1, 1)
    end
  end
  local NewWidget = self.WidgetBP.List_StepItem:GetEntryWidgetFromItem(self:StepToIndex(index))
  if NewWidget then
    NewWidget.CanvasPanel_Selectd:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    NewWidget:PlayAnimation(NewWidget.Select_In)
  end
  self.SelectStepIndex = index
end

function c_UMG_WP_WPRR_MapMessage:OnStepHovered(_, widget)
  widget:PlayAnimation(widget.Hover)
end

function c_UMG_WP_WPRR_MapMessage:OnStepUnhovered(_, widget)
  widget:PlayAnimation(widget.Hover, 0, 1, 1)
end

function c_UMG_WP_WPRR_MapMessage:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  ShowImage:SetBrushFromTexture(IconObject, true)
end

function c_UMG_WP_WPRR_MapMessage:Btn_Add_OnButtonClicked()
  if self.MapView:IsInTween() then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local Delta = self.AddAlphaDelta
  local ViewPos = self.UMG_WP_WPRR_Map.ViewPos
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:DoZoomInOut(Delta, Location)
  self:UpdateZoom()
end

function c_UMG_WP_WPRR_MapMessage:Btn_Minus_OnButtonClicked()
  if self.MapView:IsInTween() then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local Delta = -self.SubAlphaDelta
  local ViewPos = self.UMG_WP_WPRR_Map.ViewPos
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:DoZoomInOut(Delta, Location)
  self:UpdateZoom()
end

function c_UMG_WP_WPRR_MapMessage:Slider_Map_OnValueChanged(fValue)
  if math.abs(fValue - self.MapView:GetAlpha()) < 1.0E-5 then
    return
  end
  if self.MapView:IsInTween() or fValue > self.MapView:GetAlpha() then
  else
  end
  local ViewPos = self.UMG_WP_WPRR_Map.ViewPos
  local Location = self.MapView:WidgetPosToMapLocation(ViewPos)
  self.MapView:SetAlphaAtLocation(fValue, Location)
  self:SetWidgetLuaBindingValue("Zoom", self.MapView:GetAlpha())
end

function c_UMG_WP_WPRR_MapMessage:UpdateZoom(TargetAlpha)
  local Alpha = TargetAlpha or self.MapView:GetAlpha()
  self:SetWidgetLuaBindingValue("Zoom", Alpha)
  self:SetWidgetLuaBindingValue("Zoom0", Alpha)
end

function c_UMG_WP_WPRR_MapMessage:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    return self:OnGamepadRS(UIInputEvent.AxisValue)
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Left then
    return self:OnGamepadDLeft()
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Right then
    return self:OnGamepadDRight()
  end
  return false
end

function c_UMG_WP_WPRR_MapMessage:OnGamepadRS(MoveVec)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return false
  end
  local CurValue = self.WidgetBP.Slider_Map:GetValue()
  local NewValue = CurValue
  local SliderStep = self.WidgetBP.Slider_Map.StepSize
  if MoveVec.Y > 0 then
    NewValue = CurValue + SliderStep
  elseif MoveVec.Y < 0 then
    NewValue = CurValue - SliderStep
  end
  if CurValue == NewValue then
    return false
  end
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.Slider_Map, NewValue)
  return true
end

function c_UMG_WP_WPRR_MapMessage:OnGamepadDLeft()
  return self:SelectStepIndexByGamepad(false)
end

function c_UMG_WP_WPRR_MapMessage:OnGamepadDRight()
  return self:SelectStepIndexByGamepad(true)
end

function c_UMG_WP_WPRR_MapMessage:SelectStepIndexByGamepad(bAdd)
  if self.FlowData == nil or nil == self.FlowData.StepList then
    return false
  end
  local NewIndex = self.SelectStepIndex
  if bAdd then
    NewIndex = NewIndex + 1
  else
    NewIndex = NewIndex - 1
  end
  NewIndex = math.min(math.max(NewIndex, 0), #self.FlowData.StepList)
  self:ProcessSelectSetByIndex(NewIndex)
  return true
end

return c_UMG_WP_WPRR_MapMessage
