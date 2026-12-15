local MULTIREWARD_DUNGEON_TYPE = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
local c_UMG_DungeonLevelSelectUI_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonLevelSelectUI_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitCountTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Shop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_JeweledBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextProperty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxEntry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_EntryName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_EntryDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxEnemy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextEnemyTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextRewardPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_FristReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_FirstRewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_RewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Txt_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextRecommendLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextDisChallengeDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_InputPrompt_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Switch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Panel_Reward_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_HB_MaxBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Add_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Reduce_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Quantity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Umg_MultipleReward_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Umg_MultipleReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_BoxCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Count_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Count_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_Quantity_HB_MaxBtn_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.RewardSystem = self:GetSubModuleSystem("ButlerRewardSystem")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.BindTab_LvList = {}
  self.BindTab_RewardList = {}
  self.BindTab_RewardFirstList = {}
  self.PossibleEnemyTab = {}
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  self.CurLvWidgetIndex = 0
  self.IsFirstRewardCompleted = false
  self.IsWeeklyDetailsMode = false
  self.bindId0 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Level.BP_OnEntryInitialized, self, self.RefreshSelectBtnList)
  self.bindId1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Dungeon_Right.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  self.bindId2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Dungeon_Right.UMG_BtnChallenge.Btn_ClickArea.OnClicked, self, self.ButtonChallenge_OnButtonClicked)
  self.bindId3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Dungeon_Right.List_FirstReward.BP_OnEntryInitialized, self, self.RefreshFirstRewardList)
  self.bindId4 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Dungeon_Right.List_Enemy.BP_OnEntryInitialized, self, self.RefreshEnemyList)
  self.bindId5 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Btn_ClickArea.OnClicked, self, self.ButtonCloseGroup_OnButtonClicked)
  self.OnEntryReleasedHandle_EntryBtn = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Level.BP_OnEntryReleased, self, self.OnEntryReleased_EntryBtn)
  if self.RewardSystem and self.RewardSystem.Delegate_UpdateInfoBySysControl then
    self.RewardSystem.Delegate_UpdateInfoBySysControl:Bind(self, self.UpdateInfoBySysControl)
  end
  self.RedDotHandleMap = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if self.MultiRewardActivityModule then
    self.MultiRewardActivityBindId = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId0)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId4)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId5)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle_EntryBtn)
  for _, v in pairs(self.BindTab_LvList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  if self.RewardSystem and self.RewardSystem.Delegate_UpdateInfoBySysControl then
    self.RewardSystem.Delegate_UpdateInfoBySysControl:UnBind()
  end
  if self.OnStaminaCurChangeBindID then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
  if self.RedDotUIModule then
    for _, RedDotHandle in pairs(self.RedDotHandleMap) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
    self.RedDotHandleMap = {}
  end
  if self.MultiRewardActivityModule and self.MultiRewardActivityBindId then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.MultiRewardActivityBindId)
    self.MultiRewardActivityBindId = nil
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:InitWeeklyDungeonData()
  self.IsWeeklyDetailsMode = true
  if self.RewardSystem and self.RewardSystem.InitWeeklyDungeonData then
    self.RewardSystem:InitWeeklyDungeonData()
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Reduce_WBPText", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Add_WBPText", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001028)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_InputPrompt_1_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_EntryName_Text", 1010600046)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextEnemyTitle_Text", 1010600047)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextProperty_Text", 1010600034)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextRewardPreview_Text", 1010600016)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_FirstRewardsTitle_Text", 1010600048)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_JeweledBtn_Text", 1040000008)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_Txt_Select_Text", 1010610026)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_BtnChallenge_Text_Info_Text", 1010610029)
  self.IsOpenState = true
  self.WidgetBP.UMG_Dungeon_Right.BoxProperty:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateCurDungeonGroupInfo()
  local VitalityCost = self.RewardSystem:GetCurTypeVitalityCost()
  if VitalityCost > 0 then
    self:UpdateCurrentStamina()
  else
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:RefreshDungeonLimitText()
  if self.RedDotUIModule then
    local DungeonsGroupTabInfo = self.RewardSystem:GetCurDungeonGroupInfo()
    if DungeonsGroupTabInfo and DungeonsGroupTabInfo.ID then
      self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, {
        DungeonsGroupTabInfo.ID
      })
    end
  end
  self.popup = self:GetOtherSubModule("Popup")
  self:SetShowStaminaCurrency()
  self.WidgetBP.List_Level:BP_ScrollItemIntoView(self.CurLvWidgetIndex - 1)
  self:UpdateWeeklyDungeonData()
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateWeeklyDungeonData()
  if not self.IsWeeklyDetailsMode then
    return
  end
  if not self.WidgetBP or not self.WidgetBP.UMG_Dungeon_Right then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxCost_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Overlay_level_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1925100063)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Count_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.RemainingCount = 0
  if self.RewardSystem ~= nil then
    self.RemainingCount = self.RewardSystem:GetWeeklyLeftCount()
  end
  if self.WidgetBP.UMG_Dungeon_Right.Count_Tip then
    self.WidgetBP.UMG_Dungeon_Right.Count_Tip:WBPSetState(self.RemainingCount > 0 and 0 or 1)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_Count_Tip_Text_Limit_Text", 1925100131, nil, self.RemainingCount)
  if self.WidgetBP.UMG_Dungeon_Right.UMG_BtnChallenge and self.WidgetBP.UMG_Dungeon_Right.UMG_BtnChallenge.WBPSetDisable then
    self.WidgetBP.UMG_Dungeon_Right.UMG_BtnChallenge:WBPSetDisable(self.RemainingCount <= 0)
  end
  _SP.UIManager:SwitchFocus(self.WidgetBP)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Dungeon_Right, 1)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurrentStamina()
  local ContinuousTimes = 0
  if self.RewardSystem and self.RewardSystem.GetCurDungeonContinuousTimes then
    ContinuousTimes = self.RewardSystem:GetCurDungeonContinuousTimes() or 0
  end
  local VitalityCost = self.RewardSystem:GetCurTypeVitalityCost()
  VitalityCost = VitalityCost * ContinuousTimes
  local CurVitalityTemp = _SP.NetWork:GetStaminaCur()
  local CostStrID = 1010600024
  if VitalityCost > CurVitalityTemp then
    CostStrID = 1010600025
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_Common_CurrencyCost_Text_Cost_Text", CostStrID, nil, "icon_item_770003", tostring(VitalityCost))
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateOpenShopBtn(GroupId)
  if 20300 == GroupId then
    self:SetWidgetLuaBindingValue("Btn_Shop_Visibility", UE.ESlateVisibility.Visible)
  else
    self:SetWidgetLuaBindingValue("Btn_Shop_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:SetShowStaminaCurrency()
  local DungeonsGroupTabInfo = self.RewardSystem:GetCurDungeonGroupInfo()
  if DungeonsGroupTabInfo and DungeonsGroupTabInfo.bHidden then
  else
    self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnChangedStamina)
  end
  self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not self.TopInfoController or DungeonsGroupTabInfo and DungeonsGroupTabInfo.bHidden then
  else
    self.TopInfoController:SetCurrencyInfoList({
      {ItemID = 770003, bShowAddButton = true}
    })
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:JudgeNewLvPopUp(GroupID)
  local ReVal, LatestDungeonIndex = self.RewardSystem:HasNewDungeonLevel(GroupID)
  if ReVal then
    local DungeonPopUpLua = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_DungeonLevelSelectUI_Popup_V2")
    if DungeonPopUpLua then
      local IconPath = self.RewardSystem:GetCurGroupIconPath()
      if IconPath and "" ~= IconPath then
        DungeonPopUpLua:InitData(LatestDungeonIndex, IconPath)
        self.ViewModel:OpenWidget("UMG_DungeonLevelSelectUI_Popup_V2")
      end
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:RefreshDungeonLimitText()
  local LimitType, LimitCountAll = self.RewardSystem:GeDungeonLimitData()
  if LimitCountAll > 0 then
    local CurDungeonId = self.RewardSystem:GetCurDungeonID()
    local CurDungeonsTypeInst = self.RewardSystem:GetCurDungeonTypeInstByID(CurDungeonId)
    local CurDungeonTypeLimitData = self.RepeatableDungeonSystemModule:GetDungeonTypeInstData(CurDungeonsTypeInst)
    if not CurDungeonTypeLimitData then
      _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:RefreshDungeonLimitText : _SP.ModuleManager.CurrentModule.SubModules.DungeonSystem GetDungeonTypeInstData(CurDungeonsType) is nil")
      return
    end
    self.WidgetBP.LimitCountTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CurChallengeCount = 0
    local TextLimitCountTransID = 0
    if LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week then
      CurChallengeCount = CurDungeonTypeLimitData.CountWeek or 0
      if CurChallengeCount <= 0 then
        CurChallengeCount = 0
        TextLimitCountTransID = 1010600031
      else
        TextLimitCountTransID = 1010600030
      end
    elseif LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
      CurChallengeCount = CurDungeonTypeLimitData.CountDay or 0
      if CurChallengeCount <= 0 then
        CurChallengeCount = 0
        TextLimitCountTransID = 1010600033
      else
        TextLimitCountTransID = 1010600032
      end
    end
    self:SetWidgetLuaBindingLocalizedText("LimitCountTips_Text", TextLimitCountTransID, nil, CurChallengeCount, LimitCountAll)
  else
    self.WidgetBP.LimitCountTips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:RefreshSelectBtnList(delegateID, itemIndex, itemWidget)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local IndexNum = itemIndex + 1
  local CurDungeonListData = self.RewardSystem:GetDungeonListData()
  if not CurDungeonListData[IndexNum] then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", nil, nil, "c_UMG_DungeonLevelSelectUI_Main_V2:RefreshSelectBtnList: GetDungeonListData info is nil   DataIndex:%d", IndexNum)
    return
  end
  local DungeonId = CurDungeonListData[IndexNum][1]
  local DungeonDifficult = CurDungeonListData[IndexNum][3]
  if self.RedDotUIModule then
    self.RedDotHandleMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonID_New, itemWidget.UMG_Common_RedDot, DungeonId)
  end
  if DungeonId == self.RewardSystem:GetCurDungeonID() then
    itemWidget:NativeSetSelect(true)
  end
  local DungeonUnLock = self.RewardSystem:IsDungeonUnLock(DungeonId)
  itemWidget:SetIsLock(not DungeonUnLock)
  itemWidget:SetDifficulty(math.min(math.max(0, DungeonDifficult), 3))
  local DungeonsClientTabInfo = DungeonsClientTab[DungeonId]
  if DungeonsClientTabInfo then
    local TextLevelTitle = _SP.MultiLanguageManager:GetLanguageTransData(DungeonsClientTabInfo.DungeonName)
    itemWidget.Text_LevelTitle:SetText(TextLevelTitle)
    local ImgNumPathTab = {
      "/Game/UI/Common/Atlas/Sprites/Common/Roman_numerals/img_fuben_rukou_tab_shuzi_",
      "",
      "",
      ".img_fuben_rukou_tab_shuzi_",
      "",
      ""
    }
    if IndexNum < 10 then
      ImgNumPathTab[2] = "0"
      ImgNumPathTab[5] = ImgNumPathTab[2]
    end
    ImgNumPathTab[3] = tostring(IndexNum)
    ImgNumPathTab[6] = ImgNumPathTab[3]
    local ImgNumPath = table.concat(ImgNumPathTab)
    self.RewardSystem:SetIconAsync(ImgNumPath, self, itemWidget, "ImgNum")
  end
  if self.BindTab_LvList[itemWidget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_LvList[itemWidget])
  end
  self.BindTab_LvList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn.OnClicked, self, self.OnClicked_LvListChild, IndexNum, DungeonId)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnEntryReleased_EntryBtn(DelegateID, index, Widget)
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotHandleMap[index]
    if RedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
      self.RedDotHandleMap[index] = nil
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnHidden()
  self.IsOpenState = false
  if self.RedDotUIModule then
    local DungeonListData = self.RewardSystem:GetDungeonListData()
    local DungeonIdList = {}
    for _, v in pairs(DungeonListData) do
      local DungeonId = v[1]
      DungeonIdList[#DungeonIdList + 1] = DungeonId
    end
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonID_New, DungeonIdList)
  end
  self.WidgetBP:StopAllAnimations()
  for _, v in pairs(self.BindTab_LvList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_LvList = {}
  if not self.IsWeeklyDetailsMode then
    self.ViewModel:CloseWidget("UMG_DungeonLevelSelectUI_Popup_V2")
  end
  self.HasUniFallViewReward = false
  self.HasFirstRewardsList = false
  if self.OnStaminaCurChangeBindID then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
  if self.CommonQuantityObject and self.CommonQuantityObject.UnBindChangeValueEvent then
    self.CommonQuantityObject:UnBindChangeValueEvent()
    self.CommonQuantityObject = nil
  end
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Umg_MultipleReward_Text_Limited_Text", "")
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Umg_MultipleReward_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnClicked_LvListChild(delegateID, IndexNum, DungeonId)
  local CurDungeonId = self.RewardSystem:GetCurDungeonID()
  if CurDungeonId == DungeonId then
    return
  end
  local CurItemWidget = self.WidgetBP.List_Level:GetEntryWidgetFromItem(IndexNum - 1)
  if CurItemWidget then
    CurItemWidget:NativeSetSelect(true)
  else
    return
  end
  if CurDungeonId > 0 then
    local ItemWidget = self.WidgetBP.List_Level:GetEntryWidgetFromItem(self.CurLvWidgetIndex - 1)
    if ItemWidget then
      ItemWidget:NativeSetSelect(false)
    end
  end
  self.RewardSystem:ChoseDifficultLevel(DungeonId)
  self.CurLvWidgetIndex = IndexNum
  self:UpdateCurDungeonIdInfo(DungeonId)
  self.WidgetBP.UMG_Dungeon_Right:PlayAnimation(self.WidgetBP.UMG_Dungeon_Right.Switch_In)
  if not self.IsWeeklyDetailsMode then
    self.RewardSystem:OnGuideAction("AbyssDungeonGuide_Step5")
  end
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonID_New, {DungeonId})
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonGroupInfo()
  local DungeonsGroupTabInfo = self.RewardSystem:GetCurDungeonGroupInfo()
  if DungeonsGroupTabInfo then
    self:UpdateOpenShopBtn(DungeonsGroupTabInfo.ID)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", DungeonsGroupTabInfo.DungeonGroupName)
    self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_UMG_BtnChallenge_Text_Info_Text", DungeonsGroupTabInfo.ButtonTextID)
    local CurDungeonListData = self.RewardSystem:GetDungeonListData()
    local DungeonListLen = #CurDungeonListData
    if DungeonListLen > 0 then
      self.CurLvWidgetIndex = self.RewardSystem:RefreshDungeonUnLockState()
      if not CurDungeonListData[self.CurLvWidgetIndex] then
        _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:RefreshSelectBtnList: GetDungeonListData info is nil   DataIndex:%d", self.CurLvWidgetIndex)
        return
      end
      local CurDungeonId = CurDungeonListData[self.CurLvWidgetIndex][1]
      self.RewardSystem:ChoseDifficultLevel(CurDungeonId)
      self:UpdateCurDungeonIdInfo(CurDungeonId)
      if not self.IsWeeklyDetailsMode then
        self:JudgeNewLvPopUp(DungeonsGroupTabInfo.ID)
      end
    end
    self.WidgetBP.List_Level:BP_SetListItems(DungeonListLen)
    self.WidgetBP.List_Level:PlayAnimationByOrder(0.02)
    if DungeonsGroupTabInfo.bHidden then
      self.WidgetBP.Overlay_Left:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Overlay_level_Visibility", DungeonsGroupTabInfo.bHidden and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if self.RewardSystem.RequestMultiRewardActivityData then
      self.RewardSystem:RequestMultiRewardActivityData()
    end
  else
    self:UpdateOpenShopBtn()
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonIdInfo(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local DungeonsGroupTabInfo = self.RewardSystem:GetCurDungeonGroupInfo() or {}
  local IsExistReward = false
  local DungeonsClientTabInfo = DungeonsClientTab[DungeonId]
  if DungeonsClientTabInfo then
    self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextTitle_Text", DungeonsClientTabInfo.DungeonName)
    self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextDesc_Text", DungeonsClientTabInfo.DungeonDesc)
    if DungeonsClientTabInfo.BuffText then
      self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxEntry_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_EntryDesc_Text", DungeonsClientTabInfo.BuffText)
    else
      self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxEntry_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
    IsExistReward = self:UpdateCurDungeonRewardInfo(DungeonId)
    self:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
    if DungeonsClientTabInfo.BackgroundPic and DungeonsClientTabInfo.BackgroundPic ~= "" then
      self.RewardSystem:SetIconAsync(DungeonsClientTabInfo.BackgroundPic, self, self.WidgetBP, "Image_background")
    end
  end
  IsExistReward = self:UpdateCurDungeonFirstRewardInfo(DungeonId) or IsExistReward
  if IsExistReward then
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxReward_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.RewardSystem:IsDungeonUnLock(DungeonId) then
    self.WidgetBP.UMG_Dungeon_Right.BtnChallengeSwit:SetActiveWidgetIndex(0)
    local VitalityCost = self.RewardSystem:GetCurTypeVitalityCost()
    if VitalityCost > 0 then
      self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self.WidgetBP.UMG_Dungeon_Right.BtnChallengeSwit:SetActiveWidgetIndex(1)
    local P_DungeonsTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
    local global_event_module = self:GetOtherSubModule("GlobalEvent")
    local trans_id, params
    if nil ~= global_event_module then
      trans_id, params = global_event_module:GetUnlockConditionUnFinishDesc(P_DungeonsTab[DungeonId].UnlockCondition, true)
    end
    if trans_id then
      if type(params) == "table" and #params > 0 then
        self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextDisChallengeDes_Text", trans_id, nil, table.unpack(params))
      else
        self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextDisChallengeDes_Text", trans_id)
      end
    else
      _SP.Logger.LogCfgError("P_UnlockConditionTable", P_DungeonsTab[DungeonId].UnlockCondition, "UnFinishDesc", "c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonIdInfo: Table  P_UnlockConditionTable Get Data is nil   DungeonId:%d", DungeonId)
    end
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if DungeonsGroupTabInfo.bHidden then
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
    if DungeonsClientTabInfo then
      self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_TextRecommendLevel_Text", DungeonsGroupTabInfo.ButtonUpperTextID, nil, DungeonsClientTabInfo.RecommendLevel)
    end
  end
  local SwitchBtnVisibility = (self:GetInstDropRewardCount(DungeonId) or 0) > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Switch_Visibility", SwitchBtnVisibility)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Select_Visibility", SwitchBtnVisibility)
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Reward_Txt_Visibility", SwitchBtnVisibility)
  self:UpdateCurComboMultiplierValueInfo()
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonRewardInfo(DungeonId)
  DungeonId = DungeonId or self.RewardSystem:GetCurDungeonID()
  if self.WidgetBP.UMG_Dungeon_Right.List_FirstReward then
    self.WidgetBP.UMG_Dungeon_Right.List_FirstReward:ScrollToTop()
  end
  if self.WidgetBP.UMG_Dungeon_Right.List_Reward then
    self.WidgetBP.UMG_Dungeon_Right.List_Reward:ScrollToTop()
  end
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardList = {}
  local DungeonUIModule = self:GetOtherSubModule("DungeonUIModule")
  if not DungeonUIModule then
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonRewardInfo DungeonUIModule is nil!")
  end
  local RewardTextList = DungeonUIModule and DungeonUIModule.SubModuleConfig.RewardTextList
  local CurSelectDropID, DropIndex = self.RewardSystem:GetCurRewardSelectedDropID(DungeonId)
  self:SetWidgetLuaBindingLocalizedText("UMG_Dungeon_Right_RewardsTitle_Text", (RewardTextList or {})[DropIndex] or 1010610032)
  self.RewardIdIntTab = {}
  local RewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(CurSelectDropID)
  if RewardShow then
    for _, v in pairs(RewardShow) do
      local ItemID, ItemNum = v:match("^(.-)=(.*)$")
      local LenIndex = #self.RewardIdIntTab + 1
      self.RewardIdIntTab[LenIndex] = {
        ID = tonumber(ItemID),
        Num = tonumber(ItemNum)
      }
    end
  end
  local RewardIdIntTabLen = #self.RewardIdIntTab
  if RewardIdIntTabLen < 1 then
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Reward_Visibility", UE.ESlateVisibility.Collapsed)
    return false
  else
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Dungeon_Right.List_Reward:BP_SetListItems(RewardIdIntTabLen)
    self.HasUniFallViewReward = true
    return true
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonFirstRewardInfo(DungeonId)
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.IsFirstRewardCompleted = false
  if self.RepeatableDungeonSystemModule then
    self.IsFirstRewardCompleted = not self.RepeatableDungeonSystemModule:IsDungeonFirstPass(DungeonId)
  end
  self.BindTab_RewardFirstList = {}
  self.RewardIdFistIntTab = {}
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
  if DungeonsTableInfo and DungeonsTableInfo.FirstPassRewardDrop then
    local FirstPassRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DungeonsTableInfo.FirstPassRewardDrop)
    if FirstPassRewardShow then
      for _, v in pairs(FirstPassRewardShow) do
        local ItemID, ItemNum = v:match("^(.-)=(.*)$")
        if nil == ItemID then
          _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonFirstRewardInfo FirstPassRewardShow is nil, DungeonID=%q", DungeonId)
        else
          local LenIndex = #self.RewardIdFistIntTab + 1
          self.RewardIdFistIntTab[LenIndex] = {
            ID = tonumber(ItemID),
            Num = tonumber(ItemNum)
          }
        end
      end
    else
      self.IsFirstRewardCompleted = true
    end
    if next(self.RewardIdFistIntTab) then
      self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_FristReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.UMG_Dungeon_Right.List_FirstReward:BP_SetListItems(#self.RewardIdFistIntTab)
      self.HasFirstRewardsList = true
      return true
    else
      self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_FristReward_Visibility", UE.ESlateVisibility.Collapsed)
      return false
    end
  else
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonFirstRewardInfo: Table P_RepeatableDungeonsTable Get FirstPassRewardDrop Data is nil, DungeonId:%s", tostring(DungeonId))
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_FristReward_Visibility", UE.ESlateVisibility.Collapsed)
    return false
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
  self.PossibleEnemyTab = {}
  local EnemyLen = 0
  self.MonsterLevel = nil
  if DungeonsClientTabInfo.PossibleEnemy then
    EnemyLen = #DungeonsClientTabInfo.PossibleEnemy
    if EnemyLen > 0 then
      for i = 1, EnemyLen do
        self.PossibleEnemyTab[i] = DungeonsClientTabInfo.PossibleEnemy[i]
      end
    end
    local P_RepeatableDungeonsTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonsClientTabInfo.ID)
    if P_RepeatableDungeonsTabInfo and P_RepeatableDungeonsTabInfo.MonsterLevel then
      self.MonsterLevel = P_RepeatableDungeonsTabInfo.MonsterLevel
    end
  else
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonEnemyInfo: Table  C_RepeatableDungeonsClientTable Get  PossibleEnemy Data is nil ")
  end
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_BoxEnemy_Visibility", EnemyLen > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Dungeon_Right.List_Enemy:BP_SetListItems(EnemyLen)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
  local RecommendAttrLen = 0
  if DungeonsClientTabInfo.RecommendAttr then
    RecommendAttrLen = #DungeonsClientTabInfo.RecommendAttr
    for i = 1, 3 do
      local ImgPropertyName = "ImgProperty" .. tostring(i)
      if i <= RecommendAttrLen then
        local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, DungeonsClientTabInfo.RecommendAttr[i])
        if ElementInfo and ElementInfo.ElementIconColor then
          self.RewardSystem:SetIconAsync(ElementInfo.ElementIconColor, self, self.WidgetBP.UMG_Dungeon_Right, ImgPropertyName)
          self.WidgetBP.UMG_Dungeon_Right[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self.WidgetBP.UMG_Dungeon_Right[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      else
        self.WidgetBP.UMG_Dungeon_Right[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurDungeonRecommendAttrInfo: Table  C_RepeatableDungeonsClientTable Get  RecommendAttr Data is nil")
  end
  if RecommendAttrLen > 0 then
    self.WidgetBP.UMG_Dungeon_Right.BoxProperty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_Dungeon_Right.BoxProperty:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurComboMultiplierValueInfo()
  local QuantityParams = {
    CurCount = 1,
    MinCount = 1,
    MaxCount = 1
  }
  local CurDungeonId = 0
  local ContinuousTimes = 0
  if self.RepeatableDungeonSystemModule and self.RepeatableDungeonSystemModule.GetMaxContinuousTimes and self.RewardSystem and self.RewardSystem.GetCurDungeonID then
    CurDungeonId = self.RewardSystem:GetCurDungeonID()
    QuantityParams.MaxCount = self.RepeatableDungeonSystemModule:GetMaxContinuousTimes(CurDungeonId)
  else
    _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurComboMultiplierValueInfo GetMaxContinuousTimes Failed!!")
  end
  if self.RewardSystem and self.RewardSystem.GetCurDungeonContinuousTimes then
    ContinuousTimes = self.RewardSystem:GetCurDungeonContinuousTimes()
  end
  if 0 == (ContinuousTimes or 0) then
    if self.RepeatableDungeonSystemModule and self.RepeatableDungeonSystemModule.SyncDungeonDrop then
      self.RepeatableDungeonSystemModule:SyncDungeonDrop(CurDungeonId, nil, 1)
    end
  else
    QuantityParams.CurCount = ContinuousTimes
  end
  if QuantityParams.MaxCount <= 1 then
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Quantity_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Text", self:GetFormattedTransText(1010610038, tostring(QuantityParams.CurCount)))
  self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Panel_Quantity_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.CommonQuantityObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Dungeon_Right.UMG_Common_Quantity)
  if self.CommonQuantityObject and self.CommonQuantityObject.BindChangeValueEvent and self.CommonQuantityObject.SetParams then
    QuantityParams.MinCount = math.min(QuantityParams.MinCount, QuantityParams.MaxCount)
    QuantityParams.CurCount = math.min(QuantityParams.MaxCount, math.max(QuantityParams.MinCount, QuantityParams.CurCount))
    self.CommonQuantityObject:SetParams(QuantityParams)
    self.CommonQuantityObject:BindChangeValueEvent(self, self.OnComboMultiplierValueChange)
  else
    _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:UpdateCurComboMultiplierValueInfo CommonQuantityObject Init Failed!!")
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if 0 ~= ErrorCode or not Data then
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main_V2:OnMultiRewardActivityDataUpdate Callback returned empty data  MultiRewardActivityPlayType: ", tostring(MultiRewardActivityPlayType), "   TargetID: ", tostring(TargetID))
    return
  end
  local RequestDungeonTypeID
  if self.RewardSystem and self.RewardSystem.GetCurDungeonTypeInstByID and self.RewardSystem.GetCurDungeonID then
    RequestDungeonTypeID = self.RewardSystem:GetCurDungeonTypeInstByID(self.RewardSystem:GetCurDungeonID())
  end
  if nil ~= TargetID and TargetID == RequestDungeonTypeID and MULTIREWARD_DUNGEON_TYPE == MultiRewardActivityPlayType then
    local CountType = Data.CountType
    local RemainCount = Data.bCountReady == true and Data.RemainCount or 0
    local MaxCount = Data.Count
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Umg_MultipleReward_Text_Limited_Text", _SP.FormatMultiRewardActivityTips(CountType, RemainCount, MaxCount) or "")
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_Umg_MultipleReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnComboMultiplierValueChange(Value)
  if self.RepeatableDungeonSystemModule and self.RepeatableDungeonSystemModule.SyncDungeonDrop and self.RewardSystem and self.RewardSystem.GetCurDungeonID then
    local CurDungeonId = self.RewardSystem:GetCurDungeonID()
    self.RepeatableDungeonSystemModule:SyncDungeonDrop(CurDungeonId, nil, Value)
    self:UpdateCurrentStamina()
    self:SetWidgetLuaBindingValue("UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Text", self:GetFormattedTransText(1010610038, tostring(Value)))
  else
    _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:OnComboMultiplierValueChange SyncDungeonDrop Failed!!")
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdIntTab[IndexNum]
  if RewardIdIntTab then
    local ItemText = RewardIdIntTab.Num > 0 and RewardIdIntTab.Num or nil
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardIdIntTab.ID, ItemText, nil, true)
    if self.BindTab_RewardList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardList[itemWidget])
    end
    self.BindTab_RewardList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, IndexNum, false)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:RefreshFirstRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdFistIntTab[IndexNum]
  if RewardIdIntTab then
    local ItemText = RewardIdIntTab.Num > 0 and RewardIdIntTab.Num or nil
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardIdIntTab.ID, ItemText, nil, true)
    local RewardState = self.IsFirstRewardCompleted and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(itemWidget, RewardState)
    if self.BindTab_RewardFirstList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstList[itemWidget])
    end
    self.BindTab_RewardFirstList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, IndexNum, true)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:RefreshEnemyList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EnemyIdInt = self.PossibleEnemyTab[IndexNum]
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterSubModule then
    _SP.Logger.LogError("c_UMG_DungeonLevelSelectUI_Main_V2:RefreshEnemyList error! can not find BattleMonsterSubModule! delegateID is %q, itemIndex is %q, itemWidget is %s", tostring(itemWidget.WidgetName))
    return
  end
  local MonsterInfo = BattleMonsterSubModule:GetMonsterInfoByInstanceID(EnemyIdInt)
  if MonsterInfo then
    local HeadIconConfigIconPath = BattleMonsterSubModule:GetMonsterIconPathByIconID(MonsterInfo.IconID)
    if HeadIconConfigIconPath then
      self.RewardSystem:SetIconAsync(HeadIconConfigIconPath, self, itemWidget, "ImgAvatar")
    end
    if not self.MonsterLevel then
      if nil ~= BattleMonsterSubModule then
        self.MonsterLevel = BattleMonsterSubModule:GetBattleMonsterFinalLevel(EnemyIdInt)
      else
        self.MonsterLevel = 0
        _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2:RefreshEnemyList : BattleMonsterSubModule is nil   EnemyId:%d", EnemyIdInt)
      end
    end
    local LvStr = _SP.MultiLanguageManager:GetLanguageTransData(1010600014) .. tostring(self.MonsterLevel)
    itemWidget.TextLevel:SetText(LvStr)
    local ImgPropertyVisi = false
    if MonsterInfo.ElementResistance then
      local TempVarInt = MonsterInfo.ElementResistance[1]
      if TempVarInt then
        local CharacterElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, TempVarInt)
        if CharacterElementInfo and CharacterElementInfo.ElementIconColor then
          self.RewardSystem:SetIconAsync(CharacterElementInfo.ElementIconColor, self, itemWidget, "ImgProperty")
          ImgPropertyVisi = true
        end
      end
    end
    if not ImgPropertyVisi then
      itemWidget.ImgProperty:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      itemWidget.ImgProperty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local MonsterTier = BattleMonsterSubModule:GetMonsterTypeByInstanceID(EnemyIdInt)
    if MonsterTier then
      itemWidget.MonsterTierMarkSwit:SetActiveWidgetIndex(MonsterTier - 1)
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:UpdateInfoBySysControl()
  self:UpdateCurDungeonGroupInfo()
  local CurDungeonId = self.RewardSystem:GetCurDungeonID()
  self:UpdateCurDungeonIdInfo(CurDungeonId)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnClicked_RewardListChild(delegateID, SelectIndex, IsFirstReward)
  if not self.IsOpenState then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2 : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local RewardIdIntTab
  if IsFirstReward then
    RewardIdIntTab = self.RewardIdFistIntTab
  else
    RewardIdIntTab = self.RewardIdIntTab
  end
  local Len = #RewardIdIntTab
  if Len > 0 then
    local ItemListIdsV = {}
    for i = 1, Len do
      ItemListIdsV[i] = RewardIdIntTab[i].ID
    end
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = SelectIndex}
    self.PopupSystem:OnShowPropsTips(args, "DungeonLevelSelectUI")
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:ButtonChallenge_OnButtonClicked()
  if self.IsWeeklyDetailsMode then
    if self.RemainingCount > 0 then
      self.RewardSystem:EnterDungeon()
    else
      local Popup = self:GetOtherSubModule("Popup")
      if Popup then
        Popup:ShowToastWidgetByID(1925100275)
      end
    end
    return
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:ButtonCloseGroup_OnButtonClicked()
  if self.IsWeeklyDetailsMode then
    self.ParentSubModule:CloseWidget(self.WidgetName)
    self.IsOpenState = false
    return
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:BindEvent_Btn_Shop_OnClicked()
  if not self.IsOpenState then
    return
  end
  local ShopModule = _SP.ModuleManager.CurrentModule.SubModules.ShopModule
  if ShopModule then
    local ShopID = 199
    ShopModule:OpenShop(ShopID)
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:BindEvent_UMG_Dungeon_Right_Btn_Switch_ButtonClickedEvent()
  local CurDungeonId = self.RewardSystem:GetCurDungeonID()
  local CurSelectDropID = self.RewardSystem:GetCurSelectDropID()
  self.SelectRewardUISwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("DungeonsSelectRewardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenDungeonsSelectRewardUI", {
    DungeonID = CurDungeonId,
    SelectDropID = CurSelectDropID,
    LuaObject = self,
    ConfirmCallback = self.UpdateCurDungeonRewardInfo
  })
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnChangedStamina(curStamina)
  self:UpdateCurrentStamina()
end

function c_UMG_DungeonLevelSelectUI_Main_V2:TrackOnClose()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Battle_Interface_Leave, event_data)
end

function c_UMG_DungeonLevelSelectUI_Main_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:OnClicked_RewardListChild(-1, 1, self.HasFirstRewardsList)
    return true
  end
  return false
end

function c_UMG_DungeonLevelSelectUI_Main_V2:GetInstDropRewardCount(DungeonId)
  local P_RepeatableDungeonsConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
  if P_RepeatableDungeonsConfig then
    local RewardDropList = P_RepeatableDungeonsConfig.RewardDrop
    if RewardDropList and type(RewardDropList) == "table" then
      return #RewardDropList
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main_V2:GetFormattedTransText(TransID, ...)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  local Args = {
    ...
  }
  if 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

return c_UMG_DungeonLevelSelectUI_Main_V2
