local POSSIBLE_REWARD_TYPE = {
  NormalReward = 1,
  ExtraReward = 2,
  MultiActReward = 3,
  Unknown = 99
}
local c_UMG_Dungeon_Settlement_Victory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Settlement_Victory:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Exit_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ReChallenge_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_Btn_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CountDown_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CountDown_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardBoxSwit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextItem_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SysDungeonsSettlement = self:GetSubModuleSystem("GameDungeonSettlementUI")
  self.SysDungeonSettlementData = self:GetSubModuleSystem("GameDungeonSettlementData")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BtnExitHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Exit.Btn_ClickArea.OnClicked, self, self.BtnExit_OnButtonClicked)
  self.BtnReChallengeHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Light.Btn_ClickArea.OnClicked, self, self.BtnReChallenge_OnButtonClicked)
  self.ExitBtnStr = _SP.MultiLanguageManager:GetLanguageTransData(1010600056)
  self.CUrrencyFuncTable = {
    [770003] = {
      RegistFunc = c_UMG_Dungeon_Settlement_Victory._RegistFuncStamina,
      UnRegistFunc = c_UMG_Dungeon_Settlement_Victory._UnRegistFuncStamina
    }
  }
  self.AnimInName = "Settlement_Success_In"
  self.AnimOutName = "Settlement_Success_Out"
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", 1010600004)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", 1010600004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1010600005)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_WBPText", 1010600073)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_WBPText", 1010600023)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_InputPrompt_WBPText", 1000001025)
  self.RewardItemIdTab = {}
  self.RewardItemNumTab = {}
  self.bHouseNotAgain = nil
  self.InitDataHandle = self.SysDungeonsSettlement.Delegate_InitInfoWithOpenUI:Register(self, self.InitVictoryData)
end

function c_UMG_Dungeon_Settlement_Victory:OnShow()
  self.bClose = false
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = self.AnimInName,
    LuaObject = self,
    Callback = self.OnAnimInFinished,
    CallbackParams = {},
    AnimationParams = {PlayMode = 0}
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Dungeon_Settlement_Victory:OnHidden()
  self:_StopTimer()
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_Dungeon_Settlement_Victory:OnUnInitialize()
  self:UnRegistCurrency()
  if self.BtnExitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnExitHandle)
    self.BtnExitHandle = nil
  end
  if self.BtnReChallengeHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnReChallengeHandle)
    self.BtnReChallengeHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.SysDungeonsSettlement and nil ~= self.InitDataHandle then
    self.SysDungeonsSettlement.Delegate_InitInfoWithOpenUI:UnRegister(self.InitDataHandle)
    self.SysDungeonsSettlement = nil
    self.InitDataHandle = nil
  end
end

function c_UMG_Dungeon_Settlement_Victory:OnAnimInFinished()
end

function c_UMG_Dungeon_Settlement_Victory:InitBaseSettlement(Luaobject, Callback, CurTypeVitalityCost)
  self.LuaObject = Luaobject
  self.CloseCallBack = Callback
  self.CurTypeVitalityCost = CurTypeVitalityCost
  if not self.SysDungeonSettlementData:CanRechallenge() then
    self:SetWidgetLuaBindingLocalizedText("Btn_Exit_WBPText", 1000002001)
    self:SetWidgetLuaBindingValue("VB_Btn_Light_Visibility", UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
    self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Key_Console_WBPText", 1000001001)
  else
    if self.SysDungeonSettlementData:IsWorldLevelBossSettlement() then
      self:SetWidgetLuaBindingLocalizedText("Btn_Exit_WBPText", 1000012162)
    else
      self:SetWidgetLuaBindingLocalizedText("Btn_Exit_WBPText", 1010600023)
    end
    self:SetWidgetLuaBindingValue("VB_Btn_Light_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
    self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Key_Console_WBPText", 1000001002)
    self:SetWidgetLuaBindingLocalizedText("Btn_Light_Key_Console_WBPText", 1000001004)
  end
  local CostID = 770003
  self:SetCost(CostID, CurTypeVitalityCost)
  self:UpdateCurrentStamina()
end

function c_UMG_Dungeon_Settlement_Victory:InitVictoryData(ParamsVars)
  local Result = ParamsVars and ParamsVars.Result
  local Luaobject = ParamsVars and ParamsVars.Luaobject
  local Callback = ParamsVars and ParamsVars.Callback
  local Rewards = ParamsVars and ParamsVars.RewardList or {}
  local ExtraRewards = ParamsVars and ParamsVars.ExtraRewardList or {}
  local MultiActItemsRewards = ParamsVars and ParamsVars.MultiActItems or {}
  self.MultiRate = ParamsVars and ParamsVars.MultiRate
  self.CountDownTime = ParamsVars and ParamsVars.CountDownTime
  self.ContinuousTimes = ParamsVars and ParamsVars.ContinuousTimes or 0
  local HouseRemainCount = ParamsVars and ParamsVars.RemainCount or 0
  local CurDungeonId, CurTypeVitalityCost, CurRecommendLevel, LimitType, TypeLimitCountAll = self.SysDungeonSettlementData:GetCurDungeonData()
  self:InitBaseSettlement(Luaobject, Callback, CurTypeVitalityCost)
  self:InitSuccessBtnInfo(CurDungeonId)
  table.sort(Rewards, self.SortItem)
  table.sort(ExtraRewards, self.SortItem)
  table.sort(MultiActItemsRewards, self.SortItem)
  self.RewardLen = #Rewards
  self.ExtraRewardLen = #ExtraRewards
  self.MultiActItemsRewardLen = #MultiActItemsRewards
  local LenRewards = self.RewardLen + self.ExtraRewardLen + self.MultiActItemsRewardLen
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if 0 == LenRewards then
    local TipId = 1010600066
    if Result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
      TipId = 1010600052
    elseif Result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_STAMINA_NOT_ENOUGH then
      TipId = 1010610025
    end
    self:SetWidgetLuaBindingLocalizedText("Settlement_LimitReached", TipId)
    self:SetWidgetLuaBindingValue("Settlement_RewardBoxSwit", 1)
  else
    self:SetWidgetLuaBindingValue("Settlement_RewardBoxSwit", 0)
    self.DungeonRewardsData = {}
    self.RewardItemIdTab = {}
    self.RewardItemNumTab = {}
    self.LuaIndexToControllerID = {}
    for i = 1, LenRewards do
      local NowItemData
      local PossibleRewardType = self:_GetRewardCategoryByLuaIndex(i)
      if PossibleRewardType == POSSIBLE_REWARD_TYPE.MultiActReward then
        NowItemData = MultiActItemsRewards[i]
      elseif PossibleRewardType == POSSIBLE_REWARD_TYPE.ExtraReward then
        NowItemData = ExtraRewards[i - self.MultiActItemsRewardLen]
      elseif PossibleRewardType == POSSIBLE_REWARD_TYPE.NormalReward then
        NowItemData = Rewards[i - self.MultiActItemsRewardLen - self.ExtraRewardLen]
      end
      if NowItemData then
        local ItemType = 0
        if NowItemData.item_id and ItemTable[NowItemData.item_id] and ItemTable[NowItemData.item_id].ShowType then
          ItemType = ItemTable[NowItemData.item_id].ShowType
        else
          _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:InitVictoryData NowItemData.item_id:%s pls check", tostring(NowItemData.item_id))
        end
        self.RewardItemIdTab[i] = NowItemData.item_id
        self.RewardItemNumTab[i] = NowItemData.item_num
        self.DungeonRewardsData[i] = {
          ItemNum = NowItemData.item_num,
          Item_ID = NowItemData.item_id,
          ItemType = ItemType
        }
      end
    end
    self.WidgetBP.List_Reward:BP_SetListItems(LenRewards)
  end
  if ItemTableReader then
    local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
    if itemData and itemData.Icon then
      local IconPathHere = itemData.Icon
      self.IconLoader:LoadIcon(IconPathHere, self, self.OnLoadIcon, self.WidgetBP.Btn_ReChallenge.Icon_Currency)
    end
  end
  self:InitDungeonCount(CurDungeonId, HouseRemainCount)
end

function c_UMG_Dungeon_Settlement_Victory:InitDungeonCount(CurDungeonId, HouseRemainCount)
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystemModule then
    return
  end
  local DungeonData = RepeatableDungeonSystemModule:GetDungeonData(CurDungeonId)
  if not DungeonData then
    return
  end
  local EnumDungeonType = _SP.DataManager.DataEnumTypeConfig.DungeonType
  if DungeonData.DungeonType ~= EnumDungeonType.House then
    return
  end
  self.bHouseNotAgain = HouseRemainCount <= 0
  self.WidgetBP.Btn_Light:WBPSetDisableNotHit(self.bHouseNotAgain)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Function_Tip_Text_Limit_Text", 1925100131, nil, HouseRemainCount)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_State", self.bHouseNotAgain and 1 or 0)
  self:SetWidgetLuaBindingValue("CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Dungeon_Settlement_Victory.SortItem(ItemA, ItemB)
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  local ItemAInfo = ItemTable[ItemA.item_id]
  local ItemBInfo = ItemTable[ItemB.item_id]
  local rareA = ItemAInfo and ItemAInfo.Rare or 0
  local rareB = ItemBInfo and ItemBInfo.Rare or 0
  local itemIDA = ItemA.item_id or 0
  local itemIDB = ItemB.item_id or 0
  if rareA == rareB then
    return itemIDA < itemIDB
  end
  return rareA > rareB
end

function c_UMG_Dungeon_Settlement_Victory:BindEvent_List_Reward_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:BindEvent_List_Reward_BP_OnEntryInitialized Index is nil pls Check")
    return
  end
  local LuaIndex = Index + 1
  local RewardID = self.RewardItemIdTab[LuaIndex]
  local RewardNumStr = tostring(self.RewardItemNumTab[LuaIndex])
  local ItemData = self.DungeonRewardsData[LuaIndex]
  if not ItemData then
    _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:BindEvent_List_Reward_BP_OnEntryInitialized ItemData is nil pls Check")
    return
  end
  self.LuaIndexToControllerID[LuaIndex] = EntryControllerID
  local ItemEntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not ItemEntryController then
    _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:BindEvent_List_Reward_BP_OnEntryInitialized GetWidgetLuaObjectByID Failed pls Check")
    return
  end
  ItemEntryController:InitView()
  ItemEntryController:SetItemID(RewardID, RewardNumStr)
  ItemEntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickReawrdItem, 0, ItemData, LuaIndex)
  local PossibleRewardType = self:_GetRewardCategoryByLuaIndex(LuaIndex)
  if PossibleRewardType == POSSIBLE_REWARD_TYPE.ExtraReward then
    ItemEntryController:SetTag_Slot_CornerTag("TextTag")
  elseif PossibleRewardType == POSSIBLE_REWARD_TYPE.MultiActReward then
    ItemEntryController:SetTag_Slot_CornerTag("TextTag", "Activity")
  end
end

function c_UMG_Dungeon_Settlement_Victory:OnClickReawrdItem(delegateID, ItemData, LuaIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:OnClickReawrdItem no PopUpModule Pls Check")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = self.RewardItemIdTab,
    CurClickIndex = LuaIndex,
    isShowJumpLocked = true
  }
  self.PopupSystem:OnShowPropsTips(args, "GameDungeonSettlementUI")
end

function c_UMG_Dungeon_Settlement_Victory:BindEvent_List_Reward_BP_OnEntryReleased()
end

function c_UMG_Dungeon_Settlement_Victory:InitSuccessBtnInfo(CurDungeonId)
  self.IsShowNextLevel, self.IsHighestLevel, self.IsNextLevelUnlock, self.DungeonsGroupNameId, self.NextDungeonId = self.SysDungeonSettlementData:GetSettlementSuccessBtnInfoByID(CurDungeonId)
  self.WidgetBP.Btn_Light:WBPSetDisable(false)
  if self.IsShowNextLevel then
    self:SetWidgetLuaBindingLocalizedText("Btn_Light_WBPText", 1010600061)
    if self.IsHighestLevel then
      self.WidgetBP.Btn_Light:WBPSetDisable(true)
    end
  else
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      local DungeonData = RepeatableDungeonSystemModule:GetDungeonData(CurDungeonId)
      if DungeonData then
        local EnumDungeonType = _SP.DataManager.DataEnumTypeConfig.DungeonType
        if DungeonData.DungeonType == EnumDungeonType.Abyss or DungeonData.DungeonType == EnumDungeonType.ZombieWave or DungeonData.DungeonType == EnumDungeonType.WorldLevelBoss or DungeonData.DungeonType == nil then
          self:SetWidgetLuaBindingLocalizedText("Btn_ReChallenge_WBPText", 1010600022)
        else
          self:SetWidgetLuaBindingLocalizedText("Btn_ReChallenge_WBPText", 1010600073)
          if self.ContinuousTimes > 1 then
            local BtnText = table.concat({
              _SP.MultiLanguageManager:TryGetLocalizedText(1010600073),
              self:GetFormattedTransText(1010610037, tostring(self.ContinuousTimes))
            })
            self:SetWidgetLuaBindingValue("Btn_Light_WBPText", BtnText)
          else
            self:SetWidgetLuaBindingLocalizedText("Btn_Light_WBPText", 1010600073)
          end
        end
      end
    end
  end
  self:CheckTrailDungeonFirstPass(CurDungeonId)
end

function c_UMG_Dungeon_Settlement_Victory:ChallengeNext()
  local PopupSM = self:GetOtherSubModule("Popup")
  if not PopupSM then
    _SP.Logger.LogError("Popup SubModule is nil")
    return
  end
  local PopupSystem = PopupSM:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogError("PopupSystem is nil")
    return
  end
  if self.IsHighestLevel then
    PopupSystem:ShowToastWidgetByID(1010600062, _SP.LocalizeUtil.LocalizeMark(0), self.DungeonsGroupNameId)
  else
    local DungeonClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, self.NextDungeonId)
    if not DungeonClientTabInfo then
      _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:ChallengeNext DungeonClientTabInfo is nil pls check")
      return
    end
    local DungeonNameId = DungeonClientTabInfo.DungeonName
    if self.IsNextLevelUnlock then
      self:ShowDialog(1010600064, DungeonNameId)
    else
      PopupSystem:ShowToastWidgetByID(1010600063, _SP.LocalizeUtil.LocalizeMark(0), DungeonNameId)
    end
  end
end

function c_UMG_Dungeon_Settlement_Victory:ShowDialog(ContentId, ContentParamId)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory:ShowDialog Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010600008)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(ContentId)
  if ContentParamId then
    local DungeonName = _SP.MultiLanguageManager:GetLanguageTransData(ContentParamId)
    args.content = _SP.LocalizeUtil.FormatText(tips, DungeonName)
  else
    args.content = string.format(tips)
  end
  args.confirmCallBack = self.PopUpChallengeBtnForConfirm
  args.cancelCallBack = self.PopUpChallengeBtnForCancel
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_Dungeon_Settlement_Victory:PopUpChallengeBtnForConfirm()
  if self.IsShowNextLevel then
    self.ParentSubModule:ReqOpenRepeatableDungeons(self.NextDungeonId)
  else
    self.ParentSubModule:ReqOpenRepeatableDungeons()
  end
end

function c_UMG_Dungeon_Settlement_Victory:PopUpChallengeBtnForCancel()
end

function c_UMG_Dungeon_Settlement_Victory:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Dungeon_Settlement_Victory:CheckTrailDungeonFirstPass(CurDungeonId)
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystemModule then
    local DungeonData = RepeatableDungeonSystemModule:GetDungeonData(CurDungeonId)
    if not DungeonData then
      _SP.Logger.LogError("c_UMG_Dungeon_Settlement_Victory:CheckTrailDungeonFirstPass DungeonData is nil pls check")
      return
    end
    if DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTrial then
      local birstPass = RepeatableDungeonSystemModule:IsDungeonFirstPass(CurDungeonId)
      self:ShowCharacterTrialSuccess(birstPass)
    end
  end
end

function c_UMG_Dungeon_Settlement_Victory:ShowCharacterTrialSuccess(birstPass)
  self:SetWidgetLuaBindingValue("VB_Btn_Light_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("RewardBoxSwit_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("TextItem_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CountDown_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_WBPText", 1690000134)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", 1880000109)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", 1880000109)
  if birstPass then
    self:SetWidgetLuaBindingLocalizedText("TextItem_Txt_Requirement_Text", 1030000415)
  else
    self:SetWidgetLuaBindingLocalizedText("TextItem_Txt_Requirement_Text", 1030000416)
  end
  self.ExitBtnCountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ExitBtnCountdownTimer:Bind(self, self.SetExitBtnCountdown, self.CountDownTime or self.WidgetBP.CountDownTime)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.ExitBtnCountdownTimer:Start(true, 0)
end

function c_UMG_Dungeon_Settlement_Victory:OnCoreTick(DeltaTime)
  if self.ExitBtnCountdownTimer then
    self.ExitBtnCountdownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Dungeon_Settlement_Victory:_StopTimer()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.ExitBtnCountdownTimer = nil
end

function c_UMG_Dungeon_Settlement_Victory:SetExitBtnCountdown(CountDownTime)
  if not self.ExitBtnCountdownTimer then
    return
  end
  local TimeSecond = CountDownTime - self.ExitBtnCountdownTimer:GetElapsed()
  local TimeSecondInt = math.floor(TimeSecond)
  if TimeSecondInt then
    if TimeSecondInt < 0 then
      self:BtnExit_OnButtonClicked()
    else
      self:SetWidgetLuaBindingValue("CountDown_Text_Cost_Text", tostring(TimeSecondInt) .. self.ExitBtnStr)
    end
  end
end

function c_UMG_Dungeon_Settlement_Victory:_RegistFuncStamina()
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.UpdateCurrentStamina)
end

function c_UMG_Dungeon_Settlement_Victory:_UnRegistFuncStamina()
  if self.OnStaminaCurChangeBindID then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
end

function c_UMG_Dungeon_Settlement_Victory:RegistCurrency()
  if self.CurrentCostID and self.CUrrencyFuncTable[self.CurrentCostID] and self.CUrrencyFuncTable[self.CurrentCostID].RegistFunc then
    self.CUrrencyFuncTable[self.CurrentCostID].RegistFunc(self)
  end
end

function c_UMG_Dungeon_Settlement_Victory:UnRegistCurrency()
  if self.CurrentCostID and self.CUrrencyFuncTable[self.CurrentCostID] and self.CUrrencyFuncTable[self.CurrentCostID].UnRegistFunc then
    self.CUrrencyFuncTable[self.CurrentCostID].UnRegistFunc(self)
  end
end

function c_UMG_Dungeon_Settlement_Victory:SetCost(CostID, CostNum)
  self:UnRegistCurrency()
  local bShowTopCurrencyList = UE.ESlateVisibility.Collapsed
  CostID = CostID or 770003
  CostNum = CostNum or 0
  self.CurrentCostID = CostID
  self.CurrentCostNum = CostNum
  local DungeonGroupTabInfo = self.SysDungeonSettlementData:GetCurDungeonGroupInfo()
  if not (0 ~= CostNum and DungeonGroupTabInfo) or not DungeonGroupTabInfo.bHidden then
    bShowTopCurrencyList = UE.ESlateVisibility.Collapsed
  else
    bShowTopCurrencyList = UE.ESlateVisibility.Visible
    local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group)
    if CurrencyController then
      local CurrencyInfoList = {
        {ItemID = CostID, bShowAddButton = true}
      }
      CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
      self:RegistCurrency()
    end
  end
  self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group:SetVisibility(bShowTopCurrencyList)
end

function c_UMG_Dungeon_Settlement_Victory:UpdateCurrentStamina(CurrentStamina)
  local ContinuousTimes = self.ContinuousTimes or 0
  if 0 == ContinuousTimes then
    _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory:UpdateCurrentStamina ContinuousTimes is 0 !!")
  end
  local CurVitalityTemp = CurrentStamina or _SP.NetWork:GetStaminaCur()
  local CostStrID = 1010600024
  local ShowCostCount = self.CurTypeVitalityCost * ContinuousTimes
  if CurVitalityTemp >= ShowCostCount then
    self.VitalityCostLack = false
  else
    self.VitalityCostLack = true
    CostStrID = 1010600025
  end
  local CostRichText = self.SysDungeonsSettlement:GetCurrencyItemImgID(self.CurrentCostID)
  self:SetWidgetLuaBindingLocalizedText("CurrencyCost_Text_Cost_Text", CostStrID, nil, CostRichText, tostring(ShowCostCount))
end

function c_UMG_Dungeon_Settlement_Victory:BtnExit_OnButtonClicked()
  if self.bClose then
    return
  end
  self.bClose = true
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    self:StopAnimation(self.AnimInName)
    local args = {
      WidgetBP = self.WidgetBP,
      AnimationName = self.AnimOutName,
      LuaObject = self,
      Callback = self.OnAnimOutFinished,
      CallbackParams = {},
      AnimationParams = {PlayMode = 0}
    }
    self:PlayUserWidgetAnimation(args)
  else
    self:OnAnimOutFinished()
  end
  self:_StopTimer()
end

function c_UMG_Dungeon_Settlement_Victory:OnAnimOutFinished()
  if self.SysDungeonsSettlement then
    self.SysDungeonsSettlement:CloseThisWidget(1)
  end
  if self.LuaObject and self.CloseCallBack then
    self.CloseCallBack(self.LuaObject)
  end
end

function c_UMG_Dungeon_Settlement_Victory:BtnReChallenge_OnButtonClicked()
  if self.bHouseNotAgain then
    return
  end
  if self.IsShowNextLevel then
    self:ChallengeNext()
    return
  end
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystemModule then
    _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory:BtnReChallenge_OnButtonClicked", "RepeatableDungeonSystemModule is nil")
    self:CallRechallenge()
    return
  end
  RepeatableDungeonSystemModule:CheckEnterDungeonCondition(self.SysDungeonSettlementData:GetCurDungeonID(), false, true, nil, self, self.CallRechallenge)
end

function c_UMG_Dungeon_Settlement_Victory:CallRechallenge()
  if self.SysDungeonsSettlement then
    self.SysDungeonsSettlement:CloseThisWidget(2)
  end
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    local DungeonModule = _SP.ModuleManager:GetSubModule("DungeonModule")
    if nil ~= DungeonModule then
      DungeonModule:ReChallenge()
    end
  else
    self.ParentSubModule:ReqOpenRepeatableDungeons(self.SysDungeonSettlementData:GetCurDungeonID())
  end
end

function c_UMG_Dungeon_Settlement_Victory:GetFormattedTransText(TransID, ...)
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

function c_UMG_Dungeon_Settlement_Victory:_GetRewardCategoryByLuaIndex(RewardLuaIndex)
  if RewardLuaIndex <= self.MultiActItemsRewardLen then
    return POSSIBLE_REWARD_TYPE.MultiActReward
  elseif RewardLuaIndex > self.MultiActItemsRewardLen and RewardLuaIndex <= self.ExtraRewardLen + self.MultiActItemsRewardLen then
    return POSSIBLE_REWARD_TYPE.ExtraReward
  elseif RewardLuaIndex > self.ExtraRewardLen + self.MultiActItemsRewardLen and RewardLuaIndex <= self.RewardLen + self.ExtraRewardLen + self.MultiActItemsRewardLen then
    return POSSIBLE_REWARD_TYPE.NormalReward
  end
  return POSSIBLE_REWARD_TYPE.Unknown
end

return c_UMG_Dungeon_Settlement_Victory
