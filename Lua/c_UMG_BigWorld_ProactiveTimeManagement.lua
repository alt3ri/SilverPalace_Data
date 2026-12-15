local c_UMG_BigWorld_ProactiveTimeManagement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_ProactiveTimeManagement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_CurrentTimeConst = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeCurrent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeCurrentNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTargetConst = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTarget = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTargetNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Collapsed = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Time_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Time_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Time_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Lock_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Change_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GameTimeControlUISystem = self:GetSubModuleSystem("GameTimeControlUI")
  self.CurrentRotationAngle = 0
  self.BindTab_ItemListChild = {}
  self.BindTab_TimeSlotItem = {}
  self.BindTab_WeatherListChild = {}
  self.ItemAttachHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.WheelView_Time.BP_OnItemAttached, self, self.OnItemAttached)
  self.ItemInitializeHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.WheelView_Time.BP_OnEntryInitialized, self, self.OnItemInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.WheelView_Time.BP_OnEntryReleased, self, self.OnItemReleased)
  self.ItemInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.WheelView_Time.BP_OnListInitFinished, self, self.OnItemInitFinished)
  self.TimeSlotItemAttachHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnItemAttached, self, self.OnTimeSlotItemAttached)
  self.TimeSlotItemInitializeHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Time.BP_OnEntryInitialized, self, self.OnTimeSlotItemInitialized)
  self.TimeSlotItemAngleHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnItemRotate, self, self.OnTimeSlotItemAngleChanged)
  self.TimeSlotItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnEntryReleased, self, self.OnTimeSlotItemReleased)
  self.TimeSlotItemInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Time.BP_OnListInitFinished, self, self.OnTimeSlotItemInitFinished)
  self.WeatherItemInitializeHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Weather.BP_OnEntryInitialized, self, self.OnWeatherItemInitialized)
  self.WeatherItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Weather.BP_OnEntryReleased, self, self.OnWeatherItemReleased)
  self.CommonInEndHandle = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInEnd)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnUnInitialize()
  self:SetTickEnabled(false)
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_TimeSlotItem) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  for _, v in pairs(self.BindTab_WeatherListChild) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  if self.ItemAttachHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemAttachHandle)
  end
  if self.ItemInitializeHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitializeHandle)
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReleasedHandle)
  end
  if self.ItemInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitFinishedHandle)
  end
  if self.TimeSlotItemAttachHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAttachHandle)
  end
  if self.TimeSlotItemInitializeHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemInitializeHandle)
  end
  if self.TimeSlotItemAngleHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAngleHandle)
  end
  if self.TimeSlotItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemReleasedHandle)
  end
  if self.TimeSlotItemInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemInitFinishedHandle)
  end
  if self.WeatherItemInitializeHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WeatherItemInitializeHandle)
  end
  if self.WeatherItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WeatherItemReleasedHandle)
  end
  if self.CommonInEndHandle then
    self:UnRegisterCommonInAnimationEndDelegate(self.CommonInEndHandle)
    self.CommonInEndHandle = nil
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnShow()
  self.TargetTime = 0
  self.WheelAxisTickInterval = 0.2
  self.WheelAxisTickElapsed = 0
  self.WheelAxisDir = 0
  self.WheelAxisImmediate = false
  self.DPadTickInterval = 0.2
  self.DPadTickElapsed = 0
  self.DPadDir = 0
  self.DPadImmediate = false
  self:SetTickEnabled(true)
  self:InitConstValue()
  self:InitCurrentTime()
  self:InitLeftPanelButtons()
  self:SetTimeSelectionEnabled(not self:IsTODLocked())
  self:BuildTimeWheelView()
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnHidden()
  self.WidgetBP:StopAllAnimations()
  self.OptionList = nil
  self.SelectedOption = nil
  self.CurrentTimeBtnIndexN = nil
  self.WheelAxisTickInterval = nil
  self.WheelAxisTickElapsed = nil
  self.WheelAxisDir = nil
  self.WheelAxisImmediate = nil
  self.DPadTickInterval = nil
  self.DPadTickElapsed = nil
  self.DPadDir = nil
  self.DPadImmediate = nil
  self:SetTickEnabled(false)
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_ItemListChild = {}
  for _, v in pairs(self.BindTab_TimeSlotItem) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  self.BindTab_TimeSlotItem = {}
  for _, v in pairs(self.BindTab_WeatherListChild) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  self.BindTab_WeatherListChild = {}
  self.WidgetBP.List_Time:ResetArrvalOffset()
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnCommonInEnd()
  self.WidgetBP:SetTimeLock(self:IsTODLocked())
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitFinished()
  if self.OptionList and self.OptionList[1] and self.OptionList[1].TimePeriod then
    self.WidgetBP.List_Time:SetAttachedItemByIndex(self.OptionList[1].TimePeriod - 1)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemInitFinished()
  if self.OptionList and self.OptionList[1] and self.OptionList[1].TimePeriod then
    self.WidgetBP.List_Time:SetAttachedItemByIndex(self.OptionList[1].TimePeriod - 1)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:IsTODLocked()
  if self.GameTimeControlUISystem.GameBigWorldTimeModule then
    return self.GameTimeControlUISystem.GameBigWorldTimeModule:IsTODLocked()
  end
  return false
end

function c_UMG_BigWorld_ProactiveTimeManagement:SetTimeSelectionEnabled(bEnabled)
  self.TimeSelectionEnabled = true == bEnabled
  self.WidgetBP.WheelView_Time:SetIsEnabled(self.TimeSelectionEnabled)
  self.WidgetBP:SetTimeLock(not self.TimeSelectionEnabled)
  self.WidgetBP.Btn_Time:WBPSetDisableNotHit(not self.TimeSelectionEnabled)
  if self.TimeSelectionEnabled then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  else
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In_TOD)
  end
  if self.WidgetBP ~= nil and nil ~= _SP.UIManager then
    local ContextId = self.TimeSelectionEnabled and 0 or 1
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true, true, true)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:InitConstValue()
  self:SetWidgetLuaBindingLocalizedText("Text_CurrentTimeConst", 1000100024)
  self:SetWidgetLuaBindingLocalizedText("Text_TimeTargetConst", 1000100025)
  self:SetWidgetLuaBindingLocalizedText("Text_WeatherSelection_1", 1000100026)
  self:SetWidgetLuaBindingLocalizedText("Btn_Time_Text_Info_Text", 1000100029)
  self:SetWidgetLuaBindingValue("Btn_Time_Key_Console_Txt_Key_Text", "<RickTextImage_Input Key=\"Gamepad_A\">")
  self:SetWidgetLuaBindingLocalizedText("Text_Title", 1000100023)
  self:SetWidgetLuaBindingLocalizedText("Txt_Lock_Text", 1511020093)
  self:SetWidgetLuaBindingLocalizedText("Txt_Change_Text", 1511020094)
end

function c_UMG_BigWorld_ProactiveTimeManagement:InitCurrentTime()
  local GameBigWorldTimeModule = self.GameTimeControlUISystem.GameBigWorldTimeModule
  if not GameBigWorldTimeModule then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:InitCurrentTime GameBigWorldTimeModule not found")
    return
  end
  local CurrentGameTime = GameBigWorldTimeModule:GetCurrentGameTime()
  local TimeString, Hour, Minute = self:MinutesToHHMM(CurrentGameTime)
  self:SetWidgetLuaBindingLocalizedText("Text_TimeCurrentNumber", 1000100028, nil, Hour, Minute)
  self:SetWidgetLuaBindingValue("Btn_Time_bDisable", tonumber(Hour) > 24)
  local CurrentGamePeriod = GameBigWorldTimeModule:GetCurrentGameTimePeriod()
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, CurrentGamePeriod)
  if Row then
    self:SetWidgetLuaBindingLocalizedText("Text_TimeCurrent", Row.Name)
  else
    _SP.Logger.LogCfgError("P_GameTimeTable", CurrentGamePeriod, nil, "c_UMG_BigWorld_ProactiveTimeManagement:InitCurrentTime GameTimeTable Row not found for ID %q", CurrentGamePeriod)
  end
  local CurrentGameWeather = GameBigWorldTimeModule:GetCurrentGameWeather()
  local GameWeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
  if GameWeatherTable then
    for _, v in pairs(GameWeatherTable) do
      if v.PeriodID == CurrentGamePeriod and v.Weather_Type == CurrentGameWeather then
        self.GameTimeControlUISystem:SetIconAsync(v.Icon, self, self.WidgetBP, "Img_Weather_Current")
        break
      end
    end
  end
  local Desc = self.GameTimeControlUISystem:GetTimeWeatherDescByID(CurrentGamePeriod, CurrentGameWeather)
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", Desc)
end

function c_UMG_BigWorld_ProactiveTimeManagement:BuildTimeWheelView()
  self.OptionList = self.GameTimeControlUISystem:GetOptionList()
  if not self.OptionList then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:BuildTimeWheelView - OptionList is nil")
  end
  self.WidgetBP.WheelView_Time:BP_SetListItems(#self.OptionList)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized Widget is nil")
    return
  end
  if not self.OptionList then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized OptionList is nil")
    return
  end
  local Option = self.OptionList[Index + 1]
  if not Option then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized Option is nil for index %q", Index)
    return
  end
  local TargetGamePeriodTextID, TargetGamePeriod = self:GetTimePeriodNameTextID(Option.Time)
  if not TargetGamePeriodTextID then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized TargetGamePeriodTextID is nil for time %q", Option.Time)
    return
  end
  local Day = math.floor(Option.Time / 1440)
  if Day >= 1 then
    local Text_TargetTime = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1000100027), Day, _SP.MultiLanguageManager:GetLanguageTransData(TargetGamePeriodTextID))
    Widget.Text_TargetTime:SetText(Text_TargetTime)
  else
    local Text_TargetTime = _SP.MultiLanguageManager:GetLanguageTransData(TargetGamePeriodTextID)
    Widget.Text_TargetTime:SetText(Text_TargetTime)
  end
  local TimeString, Hour, Minute = self:MinutesToHHMM(Option.Time)
  local Text_TargetTimeNumber = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1000100028), Hour, Minute)
  Widget.Text_TargetTimeNumber:SetText(Text_TargetTimeNumber)
  self.BindTab_ItemListChild[Index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Time.OnClicked, self, function()
    if not self.TimeSelectionEnabled then
      return
    end
    self.WidgetBP.WheelView_Time:SetAttachedItemByIndex(Index)
    self.GameTimeControlUISystem:OnGuideAction("Tod_Step3")
  end)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnItemReleased(delegateID, itemIndex, itemWidget)
  local itemIndexN = itemIndex + 1
  if self.BindTab_ItemListChild[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[itemIndexN])
    self.BindTab_ItemListChild[itemIndexN] = nil
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnItemAttached(DelegateID, Index, Widget)
  if not self.OptionList then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized OptionList is nil")
    return
  end
  local Option = self.OptionList[Index + 1]
  if not Option then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnItemInitialized Option is nil for index %q", Index)
    return
  end
  self.SelectedOption = Option
  _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnItemAttached Selected Time Option: %s minutes  Index:%q", tostring(Option.Time), Index)
  self:UpdateWeatherSelectableList()
  self:UpdateTargetTime(Option.Time)
  self:UpdateLeftPanelButtonState(Option, true)
end

function c_UMG_BigWorld_ProactiveTimeManagement:UpdateTargetTime(TargetTime)
  self.TargetTime = TargetTime
  local TargetGamePeriodTextID, TargetGamePeriod = self:GetTimePeriodNameTextID(TargetTime)
  local Day = math.floor(TargetTime / 1440)
  if Day >= 1 then
    local Text_TargetTime = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1000100027), Day, _SP.MultiLanguageManager:GetLanguageTransData(TargetGamePeriodTextID))
    self.WidgetBP.Text_TimeTarget:SetText(Text_TargetTime)
  else
    local Text_TargetTime = _SP.MultiLanguageManager:GetLanguageTransData(TargetGamePeriodTextID)
    self.WidgetBP.Text_TimeTarget:SetText(Text_TargetTime)
  end
  local IsTargetWeatherSet = false
  local GameWeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
  if GameWeatherTable then
    for _, v in pairs(GameWeatherTable) do
      if v.PeriodID == TargetGamePeriod and v.Weather_Type == self.TargetWeather then
        self.GameTimeControlUISystem:SetIconAsync(v.Icon, self, self.WidgetBP, "Img_TimeTarget")
        IsTargetWeatherSet = true
        break
      end
    end
  end
  if not IsTargetWeatherSet then
    self.GameTimeControlUISystem:SetIconAsync(self.GameTimeControlUISystem.SubModuleConfig.RandomWeatherIconPath, self, self.WidgetBP, "Img_TimeTarget")
  end
  local TimeString, Hour, Minute = self:MinutesToHHMM(TargetTime)
  self:SetWidgetLuaBindingLocalizedText("Text_TimeTargetNumber", 1000100028, nil, Hour, Minute)
  if not self.TargetTimePeriodBG then
    if TargetGamePeriod and TargetGamePeriod > 3 then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.ChangeBG_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Night_Loop, 0, 0)
      self.TargetTimePeriodBG = "night"
    else
      self.TargetTimePeriodBG = "day"
    end
  elseif TargetGamePeriod and TargetGamePeriod > 3 then
    if self.TargetTimePeriodBG == "day" then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.ChangeBG_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Night_Loop, 0, 0)
      self.TargetTimePeriodBG = "night"
    end
  elseif self.TargetTimePeriodBG == "night" then
    self.WidgetBP:StopAnimation(self.WidgetBP.Night_Loop)
    self.WidgetBP:PlayAnimation(self.WidgetBP.ChangeBG_In)
    self.TargetTimePeriodBG = "day"
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:MinutesToHHMM(Minutes)
  if nil == Minutes then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:MinutesToHHMM Param is nil")
    return "0:00", "0", "0"
  end
  Minutes = tonumber(Minutes) % 1440
  local Hour = math.floor(Minutes / 60)
  local Minute = Minutes % 60
  return string.format("%d:%02d", Hour, Minute), string.format("%d", Hour), string.format("%02d", Minute)
end

function c_UMG_BigWorld_ProactiveTimeManagement:InitLeftPanelButtons()
  local TimePeriodListLen = self.GameTimeControlUISystem:GetTimePeriodListLen()
  self.WidgetBP.List_Time:BP_SetListItems(TimePeriodListLen)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemInitialized(DelegateID, Index, itemWidget)
  if not itemWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemInitialized  Widget is nil")
    return
  end
  local IndexN = Index + 1
  local IconPath = self.GameTimeControlUISystem:GetTimePeriodItemIconByID(IndexN)
  if IconPath then
    self.GameTimeControlUISystem:SetIconAsync(IconPath, self, itemWidget, "Img_Time")
  else
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemInitialized - cannot find Icon info in table:C_GameTimeTable by ID:%q ", IndexN)
  end
  itemWidget.image_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindTab_TimeSlotItem[IndexN] = {}
  self.BindTab_TimeSlotItem[IndexN][1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnClicked, self, self.HandleTimeBtnClick, IndexN)
  self.BindTab_TimeSlotItem[IndexN][2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnHovered, self, self.HandleTimeBtnHover, IndexN, true)
  self.BindTab_TimeSlotItem[IndexN][3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnUnHovered, self, self.HandleTimeBtnHover, IndexN, false)
  self.BindTab_TimeSlotItem[IndexN][4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnPressed, self, self.HandleTimeBtnPressed, IndexN, true)
  self.BindTab_TimeSlotItem[IndexN][5] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnReleased, self, self.HandleTimeBtnPressed, IndexN, false)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemAngleChanged(delegateID, Angle, itemWidget)
  if itemWidget then
    UE.USPUIFunctionLibrary.SetRenderTransformAngle(itemWidget.Overlay_Angle, -Angle - 144)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemReleased(delegateID, itemIndex, itemWidget)
  if not itemWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemReleased  Widget is nil")
    return
  end
  itemWidget:PlayAnimationReverse(itemWidget.Select)
  local IndexN = itemIndex + 1
  if self.BindTab_TimeSlotItem[IndexN] then
    for _, v in pairs(self.BindTab_TimeSlotItem[IndexN]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.BindTab_TimeSlotItem[IndexN] = nil
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemAttached(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemAttached Index :%q", Index)
  local IndexN = Index + 1
  self:_UpdateLeftBtnSelectAnim(IndexN)
  if not self.OptionList or not self.SelectedOption then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnTimeSlotItemAttached - SelectedOption or TimePeriod is nil")
    return
  end
  if self.SelectedOption.TimePeriod ~= IndexN then
    local Len = self.GameTimeControlUISystem:GetTimePeriodListLen() - 1
    local NextPeriodOptionIndex = self.SelectedOption.NextPeriodOptionIndex
    local PrevPeriodOptionIndex = self.SelectedOption.PrevPeriodOptionIndex
    local ToOption
    for i = 1, Len do
      if NextPeriodOptionIndex then
        ToOption = self.OptionList[NextPeriodOptionIndex]
        if ToOption then
          if ToOption.TimePeriod == IndexN then
            self.WidgetBP.WheelView_Time:SetAttachedItemByIndex(NextPeriodOptionIndex - 1)
            self:UpdateArrvalOffset(ToOption)
            break
          else
            NextPeriodOptionIndex = ToOption.NextPeriodOptionIndex
          end
        end
      end
      if PrevPeriodOptionIndex then
        ToOption = self.OptionList[PrevPeriodOptionIndex]
        if ToOption then
          if ToOption.TimePeriod == IndexN then
            self.WidgetBP.WheelView_Time:SetAttachedItemByIndex(PrevPeriodOptionIndex - 1)
            self:UpdateArrvalOffset(ToOption)
            break
          else
            PrevPeriodOptionIndex = ToOption.PrevPeriodOptionIndex
          end
        end
      end
    end
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:UpdateArrvalOffset(SelectedOption)
  local NextPeriodOptionIndex = SelectedOption.NextPeriodOptionIndex
  local PrevPeriodOptionIndex = SelectedOption.PrevPeriodOptionIndex
  local bExistPrev, bExistNext = false, false
  if NextPeriodOptionIndex then
    local NextOption = self.OptionList[NextPeriodOptionIndex]
    if NextOption and NextOption.TimePeriod and NextOption.TimePeriod ~= SelectedOption.TimePeriod then
      bExistNext = true
    end
  end
  if PrevPeriodOptionIndex then
    local PrevOption = self.OptionList[PrevPeriodOptionIndex]
    if PrevOption and PrevOption.TimePeriod and PrevOption.TimePeriod ~= SelectedOption.TimePeriod then
      bExistPrev = true
    end
  end
  if not bExistNext then
    self.WidgetBP.List_Time:ArrvalMaxOffset()
  elseif not bExistPrev then
    self.WidgetBP.List_Time:ArrvalMinOffset()
  else
    self.WidgetBP.List_Time:ResetArrvalOffset()
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:GetTimePeriodNameTextID(Time)
  local GameBigWorldTimeModule = self.GameTimeControlUISystem.GameBigWorldTimeModule
  if not GameBigWorldTimeModule then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:GetTimePeriodNameTextID GameBigWorldTimeModule not found")
    return nil, nil
  end
  local TargetGamePeriod = GameBigWorldTimeModule:CalcTimePeriod(Time)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, TargetGamePeriod)
  if Row then
    return Row.Name, TargetGamePeriod
  end
  _SP.Logger.LogCfgError("P_GameTimeTable", TargetGamePeriod, nil, "c_UMG_BigWorld_ProactiveTimeManagement:GetTimePeriodNameTextID GameTimeTable Row not found for ID %q", TargetGamePeriod)
  return nil, TargetGamePeriod
end

function c_UMG_BigWorld_ProactiveTimeManagement:UpdateLeftPanelButtonState(TargetOption, PlayAnimation)
  _SP.Logger.Log("c_UMG_BigWorld_ProactiveTimeManagement:UpdateLeftPanelButtonState")
  if not TargetOption then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:UpdateLeftPanelButtonState TargetOption is nil")
    return
  end
  if self.CurrentTimeBtnIndexN and self.CurrentTimeBtnIndexN ~= TargetOption.TimePeriod then
    self.WidgetBP.List_Time:SetAttachedItemByIndex(TargetOption.TimePeriod - 1)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:_UpdateLeftBtnSelectAnim(IndexN)
  if self.CurrentTimeBtnIndexN then
    local CurItemWidget = self.WidgetBP.List_Time:GetEntryWidgetFromItem(self.CurrentTimeBtnIndexN - 1)
    if CurItemWidget then
      CurItemWidget:PlayAnimationReverse(CurItemWidget.Select)
    end
  end
  local NextItemWidget = self.WidgetBP.List_Time:GetEntryWidgetFromItem(IndexN - 1)
  if NextItemWidget then
    NextItemWidget:PlayAnimation(NextItemWidget.Select)
    NextItemWidget.image_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CurrentTimeBtnIndexN = IndexN
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnHover(delegateID, IndexN, IsHovered)
  local BtnWidget = self.WidgetBP.List_Time:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnHover - Widget not found by IndexN:%q", IndexN)
    return
  end
  if IsHovered then
    BtnWidget:PlayAnimation(BtnWidget.Hover)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Hover)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:IsTimeBtnClickValid(IndexN)
  if not self.SelectedOption or not self.OptionList then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:IsTimeBtnClickValid - SelectedOption or OptionList is nil")
    return false
  end
  local NextTimePeriod, PreTimePeriod
  if self.SelectedOption.NextPeriodOptionIndex then
    local NextOption = self.OptionList[self.SelectedOption.NextPeriodOptionIndex]
    if NextOption then
      NextTimePeriod = NextOption.TimePeriod
    end
  end
  if NextTimePeriod ~= IndexN then
    if self.SelectedOption.PrevPeriodOptionIndex then
      local PreOption = self.OptionList[self.SelectedOption.PrevPeriodOptionIndex]
      if PreOption then
        PreTimePeriod = PreOption.TimePeriod
      end
    end
    if PreTimePeriod ~= IndexN then
      return false
    end
  end
  if not NextTimePeriod and not PreTimePeriod then
    return false
  end
  return true
end

function c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnClick(delegateID, IndexN)
  if not self.TimeSelectionEnabled then
    return
  end
  local bValid = self:IsTimeBtnClickValid(IndexN)
  if not bValid then
    _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnClick - Button click is not valid by IndexN:%q", IndexN)
    return
  end
  if self.WidgetBP.List_Time:GetAttachedEleIndex() ~= IndexN - 1 then
    self.WidgetBP.List_Time:SetAttachedItemByIndex(IndexN - 1)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnPressed(delegateID, IndexN, IsPressed)
  local BtnWidget = self.WidgetBP.List_Time:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnPressed - Widget not found by IndexN:%q", IndexN)
    return
  end
  if IsPressed then
    BtnWidget:PlayAnimation(BtnWidget.Pressed)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Pressed)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:DPadMoveByDir(Dir)
  if not self.TimeSelectionEnabled then
    return
  end
  local Total = self.WidgetBP.List_Time:GetEntryListNum()
  if not Total or Total <= 0 then
    return
  end
  local CurrentIndex = self.WidgetBP.List_Time:GetAttachedEleIndex() + 1
  local TargetIndex
  if Dir > 0 then
    TargetIndex = CurrentIndex - 1
    if TargetIndex < 1 then
      TargetIndex = Total
    end
  else
    TargetIndex = CurrentIndex + 1
    if Total < TargetIndex then
      TargetIndex = 1
    end
  end
  self:HandleTimeBtnClick(nil, TargetIndex)
end

function c_UMG_BigWorld_ProactiveTimeManagement:UpdateWeatherSelectableList()
  if not self.SelectedOption.WeatherList then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:UpdateWeatherSelectableList WeatherOptionList is nil")
    return
  end
  self.SelectedWeatherBtnIndexN = 1
  local WeatherOptionListLen = _SP.SPUtil.CountTableNum(self.SelectedOption.WeatherList)
  if self.SelectedWeatherBtnIndexN then
    self.WidgetBP.List_Weather:BP_ResetItems(WeatherOptionListLen)
    self.TargetWeather = 0
    if self.SelectedOption then
      self:UpdateTargetTime(self.SelectedOption.Time)
    end
  else
    self.WidgetBP.List_Weather:BP_SetListItems(WeatherOptionListLen)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnWeatherItemInitialized(DelegateID, Index, itemWidget)
  if not itemWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnWeatherItemInitialized  Widget is nil")
    return
  end
  local IndexN = Index + 1
  local WeatherTabId = self.SelectedOption.WeatherList[Index]
  if WeatherTabId then
    local GameWeatherConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GameWeatherConfig, WeatherTabId)
    if GameWeatherConfigRow and GameWeatherConfigRow.TextID then
      itemWidget.Text_Weather:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GameWeatherConfigRow.TextID))
    else
      _SP.Logger.LogCfgError("C_GameWeatherConfig", WeatherTabId, nil, "c_UMG_BigWorld_ProactiveTimeManagement:OnWeatherItemInitialized GameWeatherRow not found for ID %q", WeatherTabId)
    end
    local GameWeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
    if GameWeatherTable then
      for _, v in pairs(GameWeatherTable) do
        if v.PeriodID == self.SelectedOption.TimePeriod and v.Weather_Type == WeatherTabId then
          self.GameTimeControlUISystem:SetIconAsync(v.Icon, self, itemWidget, "Img_Weather")
          break
        end
      end
    end
  else
    self.GameTimeControlUISystem:SetIconAsync(self.GameTimeControlUISystem.SubModuleConfig.RandomWeatherIconPath, self, itemWidget, "Img_Weather")
    itemWidget.Text_Weather:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000100026))
  end
  if self.SelectedWeatherBtnIndexN == IndexN then
    itemWidget.Img_Hover:SetRenderOpacity(1)
    itemWidget.SelectPanel:SetRenderOpacity(1)
  else
    itemWidget.Img_Hover:SetRenderOpacity(0)
    itemWidget.SelectPanel:SetRenderOpacity(0)
  end
  if not DelegateID then
    if self.BindTab_WeatherListChild[IndexN] and self.BindTab_WeatherListChild[IndexN][1] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_WeatherListChild[IndexN][1])
      self.BindTab_WeatherListChild[IndexN][1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnClicked, self, self.WeatherListBtnClick, IndexN, WeatherTabId)
    end
    return
  end
  self.BindTab_WeatherListChild[IndexN] = {}
  self.BindTab_WeatherListChild[IndexN][1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnClicked, self, self.WeatherListBtnClick, IndexN, WeatherTabId)
  self.BindTab_WeatherListChild[IndexN][2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnHovered, self, self.WeatherListBtnHover, IndexN, true)
  self.BindTab_WeatherListChild[IndexN][3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnUnHovered, self, self.WeatherListBtnHover, IndexN, false)
  self.BindTab_WeatherListChild[IndexN][4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnPressed, self, self.WeatherListBtnPressed, IndexN, true)
  self.BindTab_WeatherListChild[IndexN][5] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button.OnReleased, self, self.WeatherListBtnPressed, IndexN, false)
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnWeatherItemReleased(DelegateID, Index, itemWidget)
  if not itemWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:OnWeatherItemReleased  Widget is nil")
    return
  end
  local IndexN = Index + 1
  if self.BindTab_WeatherListChild[IndexN] then
    for _, v in pairs(self.BindTab_WeatherListChild[IndexN]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.BindTab_WeatherListChild[IndexN] = nil
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnClick(DelegateID, IndexN, WeatherId)
  local BtnWidget = self.WidgetBP.List_Weather:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnClick - Widget not found by IndexN:%q", IndexN)
    return
  end
  self.TargetWeather = WeatherId or 0
  if self.SelectedOption then
    self:UpdateTargetTime(self.SelectedOption.Time)
  end
  if self.SelectedWeatherBtnIndexN then
    if self.SelectedWeatherBtnIndexN == IndexN then
      return
    else
      local PreBtnWidget = self.WidgetBP.List_Weather:GetEntryWidgetFromItem(self.SelectedWeatherBtnIndexN - 1)
      if PreBtnWidget then
        PreBtnWidget:PlayAnimationReverse(PreBtnWidget.Select)
      end
    end
  end
  BtnWidget:PlayAnimation(BtnWidget.Select)
  self.SelectedWeatherBtnIndexN = IndexN
end

function c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnHover(DelegateID, IndexN, IsHovered)
  local BtnWidget = self.WidgetBP.List_Weather:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnHover - Widget not found by IndexN:%q", IndexN)
    return
  end
  if self.SelectedWeatherBtnIndexN == IndexN then
    return
  end
  if IsHovered then
    BtnWidget:PlayAnimation(BtnWidget.Hover)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Hover)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnPressed(DelegateID, IndexN, IsPressed)
  local BtnWidget = self.WidgetBP.List_Weather:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:WeatherListBtnPressed - Widget not found by IndexN:%q", IndexN)
    return
  end
  if IsPressed then
    BtnWidget:PlayAnimation(BtnWidget.Pressed)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Pressed)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:BindEvent_Btn_Time_ButtonClickedEvent()
  if not self.TimeSelectionEnabled then
    return
  end
  local Now = os.clock()
  if self.BtnTimeClickTime and Now - self.BtnTimeClickTime < 1 then
    _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:BindEvent_Btn_Time_ButtonClickedEvent in click CD, ignore")
    return
  end
  self.BtnTimeClickTime = Now
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_BigWorld_ProactiveTimeManagement") then
    return
  end
  if self.WidgetBinding.Btn_Time_bDisable then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    if popup then
      popup:ShowToastWidgetByID(1000100042)
    end
    return
  end
  self.GameTimeControlUISystem:PushGameTimeWeather(self.TargetTime, self.TargetWeather)
  self.GameTimeControlUISystem:OnGuideAction("Tod_Step4")
end

function c_UMG_BigWorld_ProactiveTimeManagement:Btn_Close_OnClicked()
  self.GameTimeControlUISystem:TryExitSystem()
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnCoreTick(deltaTime)
  if self.WheelAxisDir and 0 ~= self.WheelAxisDir then
    if self.WheelAxisImmediate then
      self.WheelAxisImmediate = false
      self.WheelAxisTickElapsed = 0
    else
      local Elapsed = (self.WheelAxisTickElapsed or 0) + (deltaTime or 0)
      if Elapsed < self.WheelAxisTickInterval then
        self.WheelAxisTickElapsed = Elapsed
      else
        self.WheelAxisTickElapsed = 0
        self:WheelMoveByDir(self.WheelAxisDir)
      end
    end
  end
  if self.DPadDir and 0 ~= self.DPadDir then
    if self.DPadImmediate then
      self.DPadImmediate = false
      self.DPadTickElapsed = 0
    else
      local Elapsed = (self.DPadTickElapsed or 0) + (deltaTime or 0)
      if Elapsed < self.DPadTickInterval then
        self.DPadTickElapsed = Elapsed
      else
        self.DPadTickElapsed = 0
        local Total = self.WidgetBP.List_Time:GetEntryListNum()
        if Total and Total > 0 then
          local CurrentIndex = self.WidgetBP.List_Time:GetAttachedEleIndex() + 1
          local TargetIndex
          if self.DPadDir > 0 then
            TargetIndex = CurrentIndex - 1
            if TargetIndex < 1 then
              TargetIndex = Total
            end
          else
            TargetIndex = CurrentIndex + 1
            if Total < TargetIndex then
              TargetIndex = 1
            end
          end
          self:HandleTimeBtnClick(nil, TargetIndex)
        end
      end
    end
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:WheelMoveByDir(Dir)
  if not self.TimeSelectionEnabled then
    return
  end
  local Total = self.WidgetBP.WheelView_Time:GetEntryListNum()
  if not Total or Total <= 0 then
    return
  end
  local CurrentIndex = self.WidgetBP.WheelView_Time:GetAttachedEleIndex()
  local TargetIndex
  if Dir > 0 then
    TargetIndex = math.max(0, CurrentIndex - 1)
  else
    TargetIndex = math.min(Total - 1, CurrentIndex + 1)
  end
  if TargetIndex ~= CurrentIndex then
    self.WidgetBP.WheelView_Time:SetAttachedItemByIndex(TargetIndex)
  end
end

function c_UMG_BigWorld_ProactiveTimeManagement:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not self.TimeSelectionEnabled then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
    local NewDir = 0
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
      NewDir = 1
    else
      NewDir = -1
    end
    if bIsTrigger then
      local OldDir = self.DPadDir or 0
      self.DPadDir = NewDir
      if 0 ~= NewDir and NewDir ~= OldDir then
        self.DPadImmediate = true
        _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnKeyHappened_UIManager - DPad Trigger Begin, Dir=%q", NewDir)
        self:DPadMoveByDir(NewDir)
      end
    else
      _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnKeyHappened_UIManager - DPad Trigger End")
      self.DPadDir = 0
      self.DPadTickElapsed = 0
      self.DPadImmediate = false
    end
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LeftAxis then
    if bIsTrigger then
      local NewDir = 0
      if UIInputEvent.AxisValue.Y > 0 then
        NewDir = 1
      elseif UIInputEvent.AxisValue.Y < 0 then
        NewDir = -1
      end
      local OldDir = self.WheelAxisDir or 0
      self.WheelAxisDir = NewDir
      if 0 ~= NewDir and NewDir ~= OldDir then
        self.WheelAxisImmediate = true
        _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnKeyHappened_UIManager - LeftAxis Trigger Begin, Dir=%q", NewDir)
        self:WheelMoveByDir(NewDir)
      end
    else
      _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:OnKeyHappened_UIManager - LeftAxis Trigger End")
      self.WheelAxisDir = 0
      self.WheelAxisTickElapsed = 0
      self.WheelAxisImmediate = false
    end
    return true
  end
  return false
end

function c_UMG_BigWorld_ProactiveTimeManagement:SetTickEnabled(bEnabled)
  _SP.Logger.LogFormat("c_UMG_BigWorld_ProactiveTimeManagement:SetTickEnabled bEnable:%q", bEnabled)
  if bEnabled and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bEnabled and self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

return c_UMG_BigWorld_ProactiveTimeManagement
