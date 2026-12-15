local c_UMG_WPUI_Entrance_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_3_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_2_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_1_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_2_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_3_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EntranceReward_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EntranceReward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EntranceCollection_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_CreatureLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.InitWPInfoHandle = self.UISystem.OnEventEnterDataReady:Register(self, self.OnInitWPInfo)
  self.WeeklyPointsUpdateHandle = self.UISystem.OnWeeklyCreditDataChanged:Register(self, self.OnWeeklyPointsUpdate)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self.WidgetBP.CreatureLevel and self.RedDotUIModule then
    self.BattleRedPointHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_BattleButton, self.WidgetBP.CreatureLevel.UMG_Common_RedDot)
  end
  if self.WidgetBP.CreatureResearch and self.RedDotUIModule then
    self.WeeklyCreditRedPointHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_WeeklyCredit, self.WidgetBP.CreatureResearch.UMG_Common_RedDot)
  end
  if self.WidgetBP.CreatureBuild and self.RedDotUIModule then
    self.TalentTreeRedPointHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_TalentTreeButton, self.WidgetBP.CreatureBuild.UMG_Common_RedDot)
  end
end

function c_UMG_WPUI_Entrance_Panel:BindRedInfo()
  local WantedPosterInfoList = self.UISystem:GetWantedPosterInfoList()
  if not WantedPosterInfoList then
    _SP.Logger.LogError("c_UMG_WPUI_Entrance_Panel:BindRedInfo in WantedPosterInfoList is nil")
    return
  end
  if not self.RedDotUIModule then
    _SP.Logger.LogError("c_UMG_WPUI_Entrance_Panel:BindRedInfo in self.RedDotUIModule is nil")
    return
  end
  local ActiveEntryIdArray = self.RedDotUIModule:GetRedDotActiveDynamicIdList(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect)
  if not ActiveEntryIdArray or 0 == #ActiveEntryIdArray then
    return
  end
  local WantedPosterIdArray = self.UISystem:GetWantePosterIdByEntryId(ActiveEntryIdArray)
  if not WantedPosterIdArray or 0 == #WantedPosterIdArray then
    return
  end
  local SortWantedPosterIdArray = {}
  for i, v in ipairs(WantedPosterIdArray) do
    local Index = self.UISystem:GetWantedPosterIdIndexByWantedPosterId(v)
    SortWantedPosterIdArray[v] = Index
  end
  local sortTable = {}
  for v, index in pairs(SortWantedPosterIdArray) do
    table.insert(sortTable, {id = v, sortIndex = index})
  end
  table.sort(sortTable, function(a, b)
    return a.sortIndex < b.sortIndex
  end)
  local resultIdArray = {}
  for i, item in ipairs(sortTable) do
    table.insert(resultIdArray, item.id)
  end
  for k, CurEntryId in pairs(ActiveEntryIdArray) do
    self:RegisterMultiRedPoint(CurEntryId)
  end
  local AreaWidgetMap = {
    [1] = {
      widget = self.WidgetBP.Area_Item_1,
      handleKey = "StageEntry1RedPointHandle"
    },
    [2] = {
      widget = self.WidgetBP.Area_Item_2,
      handleKey = "StageEntry2RedPointHandle"
    },
    [3] = {
      widget = self.WidgetBP.Area_Item_3,
      handleKey = "StageEntry3RedPointHandle"
    }
  }
  for _, item in ipairs(sortTable) do
    local areaIndex = item.sortIndex
    local mapping = AreaWidgetMap[areaIndex]
    if mapping and mapping.widget and self.RedDotUIModule then
      self[mapping.handleKey] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_StageEntry, mapping.widget.UMG_Common_RedDot, item.id)
    end
  end
end

function c_UMG_WPUI_Entrance_Panel:RegisterMultiRedPoint(EntryID)
  local WantedPosterIdArray = self.UISystem:GetWantePosterIdByEntryId({EntryID})
  if WantedPosterIdArray and WantedPosterIdArray[1] then
    local DynamicInfos = {
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_StageEntry,
        DynamicId = WantedPosterIdArray[1]
      },
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect,
        DynamicId = EntryID
      }
    }
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfos)
  end
end

function c_UMG_WPUI_Entrance_Panel:OnUnInitialize()
  self.UISystem.OnEventEnterDataReady:UnRegister(self.InitWPInfoHandle)
  self.UISystem.OnWeeklyCreditDataChanged:UnRegister(self.WeeklyPointsUpdateHandle)
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterRedPointHandle()
end

function c_UMG_WPUI_Entrance_Panel:UnRegisterRedPointHandle()
  if self.RedDotUIModule and self.BattleRedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.BattleRedPointHandle)
    self.BattleRedPointHandle = nil
  end
  if self.RedDotUIModule and self.WeeklyCreditRedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.WeeklyCreditRedPointHandle)
  end
  if self.RedDotUIModule and self.TalentTreeRedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TalentTreeRedPointHandle)
    self.TalentTreeRedPointHandle = nil
  end
  if self.RedDotUIModule and self.StageEntry1RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry1RedPointHandle)
    self.StageEntry1RedPointHandle = nil
  end
  if self.RedDotUIModule and self.StageEntry2RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry2RedPointHandle)
    self.StageEntry2RedPointHandle = nil
  end
  if self.RedDotUIModule and self.StageEntry3RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry3RedPointHandle)
    self.StageEntry3RedPointHandle = nil
  end
end

function c_UMG_WPUI_Entrance_Panel:OnShow()
  self.WidgetBP.EntranceReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.OnMultiRewardActivityDataUpdatedHandle = self.UISystem.OnMultiRewardActivityDataUpdated:Register(self, self.OnMultiRewardActivityDataUpdate)
  self:InitAnim()
  self:InitStaticTrans()
  self:InitStaticIcon()
  if not self.UISystem:IsEnterDataReady() then
    self:InitAreaItemInfoPre()
  else
    self:InitAreaItemInfo()
  end
  self:CreateCurrencyWidget()
  self:ShowBySwitchShowInfo()
  self:InitFreeCount()
  self:InitCountDown()
  self:OnMultiRewardActivityDataUpdate()
  self:SetWidgetLuaBindingLocalizedText("CreatureBuild_UMG_InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("CreatureResearch_UMG_InputPrompt_WBPText", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("CreatureLevel_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("EntranceReward_UMG_InputPrompt_Txt_Key_Text", 1000001003)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_WPUI_Entrance_Panel:InitFreeCount()
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.UISystem then
    return
  end
  local FreeCount = self.UISystem:GetFreeStaminaRemaining()
  if not FreeCount or FreeCount <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local TipsStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000333) .. ": " .. FreeCount
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Text_Tips_Text", TipsStr)
end

function c_UMG_WPUI_Entrance_Panel:InitAnim()
  if not self.UISystem.hasSwitchShowInfo then
    self:PlayAnimation("Connect_In")
    _SP.UIManager:DisableInput()
  elseif 1 == self.UISystem.LogicLayer then
    self:PlayAnimation("Normal_In")
    _SP.UIManager:DisableInput()
  end
end

function c_UMG_WPUI_Entrance_Panel:Connect_In_OnAnimationEnd()
  _SP.UIManager:EnableInput()
end

function c_UMG_WPUI_Entrance_Panel:Normal_In_OnAnimationEnd()
  _SP.UIManager:EnableInput()
end

function c_UMG_WPUI_Entrance_Panel:ShowBySwitchShowInfo()
  if self.UISystem.hasSwitchShowInfo and self.UISystem.LogicLayer > 1 then
    self.UISystem.LogicLayer = self.UISystem.LogicLayer - 1
    self:ShowAreaInfoPanel(self.UISystem.curAreaIndex)
  elseif self.UISystem.hasSwitchShowInfo then
    self.UISystem.hasSwitchShowInfo = false
  end
end

function c_UMG_WPUI_Entrance_Panel:OnHidden()
  self:ClearCurrencyWidget()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if self.OnMultiRewardActivityDataUpdatedHandle then
    self.UISystem.OnMultiRewardActivityDataUpdated:UnRegister(self.OnMultiRewardActivityDataUpdatedHandle)
    self.OnMultiRewardActivityDataUpdatedHandle = nil
  end
end

function c_UMG_WPUI_Entrance_Panel:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
  else
  end
end

function c_UMG_WPUI_Entrance_Panel:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_WPUI_Entrance_Panel:OnShowCurrencyWidget(widgetName)
  if widgetName ~= self.WidgetName then
    return
  end
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Currency_1, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WantedPoster")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_Entrance_Panel:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_WPUI_Entrance_Panel:OnShow popup is nil")
  end
end

function c_UMG_WPUI_Entrance_Panel:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WPUI_Entrance_Panel:OnInitWPInfo()
  self:InitAreaItemInfo()
  self:UnRegisterWantedPosterStageRedPoint()
  self:BindRedInfo()
end

function c_UMG_WPUI_Entrance_Panel:UnRegisterWantedPosterStageRedPoint()
  if not self.RedDotUIModule then
    return
  end
  if self.StageEntry1RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry1RedPointHandle)
    self.StageEntry1RedPointHandle = nil
  end
  if self.StageEntry2RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry2RedPointHandle)
    self.StageEntry2RedPointHandle = nil
  end
  if self.StageEntry3RedPointHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.StageEntry3RedPointHandle)
    self.StageEntry3RedPointHandle = nil
  end
end

function c_UMG_WPUI_Entrance_Panel:InitStaticTrans()
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(1910000052))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(1910000179 + self.UISystem.WantedMode))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(false)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1910000052)
  self:SetWidgetLuaBindingLocalizedText("EntranceReward_Text_Title_Text", 1910000334)
  local maxNum, curNum, transID = self.UISystem:GetTalentInfo()
  self:SetWidgetLuaBindingValue("CreatureBuild_SPTextBlock_Number_1_Text", tostring(curNum))
  self:SetWidgetLuaBindingValue("CreatureBuild_SPTextBlock_Number_2_Text", "/" .. tostring(maxNum))
  self:SetWidgetLuaBindingLocalizedText("CreatureBuild_SPTextBlock_Title_Text", transID)
  local CurPoints, MaxPoints = self.UISystem:GetWeeklyPointsInfo()
  self:SetWidgetLuaBindingValue("CreatureResearch_SPTextBlock_Number_1_Text", CurPoints)
  self:SetWidgetLuaBindingValue("CreatureResearch_SPTextBlock_Number_2_Text", "/" .. MaxPoints)
  self:SetWidgetLuaBindingLocalizedText("CreatureResearch_SPTextBlock_Title_Text", 1910000240)
  local DataInfo = self.UISystem:GetBattlePassData()
  if DataInfo.MaxLevel == DataInfo.Level then
    self:SetWidgetLuaBindingValue("CreatureLevel_SPTextBlock_Number_1_Text", "")
    self:SetWidgetLuaBindingLocalizedText("CreatureLevel_SPTextBlock_Number_2_Text", 1910000163)
  else
    self:SetWidgetLuaBindingValue("CreatureLevel_SPTextBlock_Number_1_Text", DataInfo.CurExp)
    self:SetWidgetLuaBindingValue("CreatureLevel_SPTextBlock_Number_2_Text", "/" .. DataInfo.MaxExp)
  end
  self:SetWidgetLuaBindingLocalizedText("CreatureLevel_SPTextBlock_Title_Text", 1910000149, nil, DataInfo.Level)
  self:SetWidgetLuaBindingLocalizedText("EntranceCollection_Text_Title_Text", 0)
end

function c_UMG_WPUI_Entrance_Panel:InitCountDown()
  local WPEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  local starttime, endtime = WPEnterModule:GetWPSeasonTime(self.UISystem.WantedGroup)
  local curtime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if endtime <= curtime then
    self:SetWidgetLuaBindingValue("Overlay_CreatureLevel_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if not self.WidgetBP.UMG_Common_Countdown then
    return
  end
  local CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Countdown)
  if not CountdownController then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel:InitCountDown() CountdownController is nil")
    return
  end
  CountdownController:SetTime(starttime, endtime)
end

function c_UMG_WPUI_Entrance_Panel:OnWeeklyPointsUpdate()
  local CurPoints, MaxPoints = self.UISystem:GetWeeklyPointsInfo()
  self:SetWidgetLuaBindingValue("CreatureResearch_SPTextBlock_Number_1_Text", CurPoints)
  self:SetWidgetLuaBindingValue("CreatureResearch_SPTextBlock_Number_2_Text", "/" .. MaxPoints)
  self:SetWidgetLuaBindingLocalizedText("CreatureResearch_SPTextBlock_Title_Text", 1910000240)
end

function c_UMG_WPUI_Entrance_Panel:InitStaticIcon()
  local CreatureNameList = {
    [1] = "CreatureBuild",
    [2] = "CreatureResearch",
    [3] = "CreatureLevel"
  }
  for _, Name in ipairs(CreatureNameList) do
    local IconPath = self.UISystem:GetCreatureIconPath(Name)
    local Widget = self.WidgetBP[Name]
    if IconPath and Widget then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Image_Icon)
    end
  end
end

function c_UMG_WPUI_Entrance_Panel:InitAreaItemInfoPre()
  self:SetWidgetLuaBindingValue("Area_Item_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Area_Item_2_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Area_Item_3_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CreatureBuild_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CreatureResearch_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CreatureLevel_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
end

function c_UMG_WPUI_Entrance_Panel:InitAreaItemInfo()
  local WantedPosterInfoList = self.UISystem:GetWantedPosterInfoList()
  if not WantedPosterInfoList then
    _SP.Logger.LogError("c_UMG_WPUI_Entrance_Panel:InitAreaItemInfo GetWantedPosterInfoList return nil!")
    return
  end
  for i = 1, 3 do
    local AreaWidgetName = "Area_Item_" .. i
    self:SetWidgetLuaBindingLocalizedText(AreaWidgetName .. "_SPTextBlock_LockedArea_Text", 1910000211)
    if nil ~= WantedPosterInfoList[i] then
      if self.UISystem:IsWPUnlock(WantedPosterInfoList[i].ID) then
        self:SetWidgetLuaBindingLocalizedText(AreaWidgetName .. "_SPTextBlock_UnlockedArea_Text", WantedPosterInfoList[i].Name)
        self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Locked_Visibility", UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Unlocked_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:SetWidgetLuaBindingLocalizedText(AreaWidgetName .. "_SPTextBlock_LockedArea_Text", WantedPosterInfoList[i].Name)
        self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Locked_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Unlocked_Visibility", UE.ESlateVisibility.Collapsed)
      end
    else
      self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Locked_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(AreaWidgetName .. "_CanvasPanel_Unlocked_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
  self:FakeAreaLayerShowAnim(true)
end

function c_UMG_WPUI_Entrance_Panel:InitBattlePassInfo()
  local DataInfo = self.UISystem:GetBattlePassData()
  self:SetWidgetLuaBindingLocalizedText("BattlePass_Level_Text", 1910000149, nil, DataInfo.Level)
  if DataInfo.MaxLevel == DataInfo.Level then
    self:SetWidgetLuaBindingValue("BattlePass_CurExp_Text", "")
    self:SetWidgetLuaBindingLocalizedText("Text_BT_MaxExp", 1910000163)
  else
    self:SetWidgetLuaBindingValue("BattlePass_CurExp_Text", DataInfo.CurExp)
    self:SetWidgetLuaBindingValue("BattlePass_MaxExp_Text", "/" .. DataInfo.MaxExp)
  end
  self:SetWidgetLuaBindingValue("BattlePass_Percent", DataInfo.CurExp / DataInfo.MaxExp)
end

function c_UMG_WPUI_Entrance_Panel:ShowAreaInfoPanel(AreaIndex)
  local WantedPosterInfoList = self.UISystem:GetWantedPosterInfoList()
  if not WantedPosterInfoList[AreaIndex] then
    _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_Panel:ShowAreaInfoPanel AreaIndex %s in WantedPosterInfoList is nil", AreaIndex)
    return
  end
  if self.UISystem:IsWPUnlock(WantedPosterInfoList[AreaIndex].ID) then
    self:FakeAreaLayerShowAnim(false)
    self.UISystem:ShowAreaInfo(AreaIndex)
  else
    self:ShowWantedPosterLockTips(WantedPosterInfoList[AreaIndex].UnlockCondition)
  end
end

function c_UMG_WPUI_Entrance_Panel:HiddenAreaInfoPanel()
  self:FakeAreaLayerShowAnim(true)
  self.UISystem:HiddenAreaInfo()
end

function c_UMG_WPUI_Entrance_Panel:FakeAreaLayerShowAnim(bShow)
  if bShow then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CanvasPanel_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Area_Item_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Area_Item_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Area_Item_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.UISystem:IsTalentUnlock() then
      self:SetWidgetLuaBindingValue("CreatureBuild_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("CreatureBuild_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if self.UISystem:IsWeeklyPointsUnlock() then
      self:SetWidgetLuaBindingValue("CreatureResearch_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("CreatureResearch_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if self.UISystem:IsCreatureResearchUnlock() then
      self:SetWidgetLuaBindingValue("CreatureLevel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("CreatureLevel_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:PlayAnimation("Normal_In")
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CanvasPanel_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Area_Item_1_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Area_Item_2_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Area_Item_3_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CreatureBuild_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CreatureResearch_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CreatureLevel_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WPUI_Entrance_Panel:SetTitleState()
end

function c_UMG_WPUI_Entrance_Panel:CallBack_HiddenCharacterList()
  local MultipleTeamLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_MultipleTeam")
  if MultipleTeamLuaObject then
    MultipleTeamLuaObject:HiddenCharacterListPanel()
  end
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if 3 == self.UISystem.LogicLayer then
  elseif 2 == self.UISystem.LogicLayer then
  elseif 1 == self.UISystem.LogicLayer then
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_Area_Item_1_Button_Click_OnClicked()
  if not self.UISystem:IsEnterDataReady() then
    return
  end
  self:ShowAreaInfoPanel(1)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_Area_Item_2_Button_Click_OnClicked()
  if not self.UISystem:IsEnterDataReady() then
    return
  end
  self:ShowAreaInfoPanel(2)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_Area_Item_3_Button_Click_OnClicked()
  if not self.UISystem:IsEnterDataReady() then
    return
  end
  self:ShowAreaInfoPanel(3)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_CreatureBuild_Button_Click_OnClicked()
  local TreeID = self.UISystem:GetCurTreeID()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_TalentUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {TreeID = TreeID}, false)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_CreatureResearch_Button_Click_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterCredit", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_CreatureLevel_Button_Click_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterBattlePassUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "WPEntry", {}, false)
end

function c_UMG_WPUI_Entrance_Panel:BindEvent_EntranceReward_Btn_Click_OnClicked()
  local WPCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  if not WPCfg or not WPCfg.StoreJump then
    return
  end
  _SP.SystemFunctionController:ExecuteSystemJump(tonumber(WPCfg.StoreJump), _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_WPUI_Entrance_Panel:ShowWantedPosterLockTips(condID)
  if nil == condID then
    return
  end
  local global_event_module = self:GetOtherSubModule("GlobalEvent")
  local trans_id, params
  if nil ~= global_event_module then
    trans_id, params = global_event_module:GetUnlockConditionUnFinishDesc(condID, true)
  end
  if trans_id and self.PopupModule then
    if type(params) == "table" and #params > 0 then
      self.PopupModule:ShowToastWidgetByID(trans_id, nil, table.unpack(params))
    else
      self.PopupModule:ShowToastWidgetByID(trans_id)
    end
  end
end

function c_UMG_WPUI_Entrance_Panel:OnMultiRewardActivityDataUpdate()
  if not self.UISystem then
    return
  end
  self.MultiRewardActivityData = self.UISystem:GetMultiRewardActivityData()
  self:UpdateActivityTips()
end

function c_UMG_WPUI_Entrance_Panel:UpdateActivityTips()
  self.WidgetBP.Overlay_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.MultiRewardActivityData then
    return
  end
  self.WidgetBP.Overlay_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData.CountType, self.MultiRewardActivityData.RemainCount, self.MultiRewardActivityData.Count)
  self.WidgetBP.Umg_MultipleReward.Text_Limited:SetText(ShowStr)
end

function c_UMG_WPUI_Entrance_Panel:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

return c_UMG_WPUI_Entrance_Panel
