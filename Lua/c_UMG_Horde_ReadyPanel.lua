local c_UMG_Horde_ReadyPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Horde_ReadyPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Ready_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoPropertyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_EntryTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_EnemyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_RewardPreviewTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_SRichTextHighestScore = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_FirstRewardsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_RepeatRewardsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_BtnChallengeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_BoxPropertyVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxEntryVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxEnemyVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxFirstRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxRepeatRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.SysDungeonsReadyUI = self.ParentSubModule:GetSubModuleSystem("ZombieWaveReadyUI")
  self.SysDungeonsCommonUI = self.ParentSubModule:GetSubModuleSystem("ZombieWaveUICommon")
  self:SetWidgetLuaBindingLocalizedText("Ready_Name", 1930100004)
  self:SetWidgetLuaBindingLocalizedText("Ready_BtnChallengeText", 1930100003)
  self:SetWidgetLuaBindingLocalizedText("Ready_InfoPropertyTitle", 1010600034)
  self:SetWidgetLuaBindingLocalizedText("Ready_EntryTitle", 1010600046)
  self:SetWidgetLuaBindingLocalizedText("Ready_EnemyTitle", 1010600047)
  self:SetWidgetLuaBindingLocalizedText("Ready_RewardPreviewTitle", 1930200007)
  self:SetWidgetLuaBindingLocalizedText("Ready_FirstRewardsTitle", 1930200009)
  self:SetWidgetLuaBindingLocalizedText("Ready_RepeatRewardsTitle", 1930200010)
  self:SetWidgetLuaBindingValue("Ready_BoxEntryVisi", UE.ESlateVisibility.Collapsed)
  self.BindTab_RewardFirstList = {}
  self.FirstRewardItemHoveredBindID = {}
  self.BindTab_RewardList = {}
  self.RewardItemHoveredBindID = {}
  self.PossibleEnemyTab = {}
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  self.StarAward = 0
  self.bindId1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewEnemy.BP_OnEntryInitialized, self, self.RefreshEnemyList)
  self.bindId1Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewEnemy.BP_OnEntryReleased, self, self.ReleasedEnemyList)
  self.bindId2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FirstRewardsList.BP_OnEntryInitialized, self, self.RefreshFirstRewardsList)
  self.bindId2Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FirstRewardsList.BP_OnEntryReleased, self, self.ReleasedFirstRewardsList)
  self.bindId3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.RepeatRewardList.BP_OnEntryInitialized, self, self.RefreshRepeatRewardList)
  self.bindId3Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.RepeatRewardList.BP_OnEntryReleased, self, self.ReleasedRepeatRewardList)
  self.bindId4 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_BtnChallenge.Button.OnClicked, self, self.OnClicked_EnterButton)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Horde_ReadyPanel:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1Released)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2Released)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId3Released)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId4)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardFirstList = {}
  for key, value in pairs(self.FirstRewardItemHoveredBindID) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.FirstRewardItemHoveredBindID = {}
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardList = {}
  for _, v in pairs(self.RewardItemHoveredBindID) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardItemHoveredBindID = {}
end

function c_UMG_Horde_ReadyPanel:OnShow()
  self:UpdateInfo()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:AddOperation()
end

function c_UMG_Horde_ReadyPanel:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  self:RemoveOperation()
end

function c_UMG_Horde_ReadyPanel:UpdateInfo()
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local DungeonId = self.SysDungeonsReadyUI:GetCurDungeonID()
  local DungeonsClientTabInfo = DungeonsClientTab[DungeonId]
  if not DungeonsClientTabInfo then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", nil, nil, "c_UMG_Horde_ReadyPanel:UpdateCurDungeonEnemyInfo   get C_RepeatableDungeonsClientTable Info Failed By  DungeonId:%d", DungeonId)
  else
    self:SetWidgetLuaBindingLocalizedText("Ready_InfoTitle", DungeonsClientTabInfo.DungeonName)
    self:SetWidgetLuaBindingLocalizedText("Ready_InfoDesc", DungeonsClientTabInfo.DungeonDesc)
    self:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
    self:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
  end
  self:UpdateCurDungeonRewardInfo(DungeonId)
end

function c_UMG_Horde_ReadyPanel:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
  local RecommendAttrLen = 0
  if DungeonsClientTabInfo.RecommendAttr then
    RecommendAttrLen = #DungeonsClientTabInfo.RecommendAttr
    for i = 1, 2 do
      local ImgPropertyName = "ImgProperty" .. tostring(i)
      if i <= RecommendAttrLen then
        local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, DungeonsClientTabInfo.RecommendAttr[i])
        if ElementInfo and ElementInfo.ElementIconColor then
          self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIcon, self.WidgetBP[ImgPropertyName])
          self.WidgetBP[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self.WidgetBP[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      else
        self.WidgetBP[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    _SP.Logger.Log("c_UMG_Horde_ReadyPanel:UpdateCurDungeonRecommendAttrInfo: Table  C_RepeatableDungeonsClientTable Get  RecommendAttr Data is nil")
  end
  if RecommendAttrLen > 0 then
    self:SetWidgetLuaBindingValue("Ready_BoxPropertyVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Ready_BoxPropertyVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Horde_ReadyPanel:UpdateCurDungeonRewardInfo(DungeonId)
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardList = {}
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardFirstList = {}
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  local P_HordeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HordeTable, DungeonId)
  if not P_HordeTableInfo then
    _SP.Logger.LogCfgError("P_HordeTable", DungeonId, nil, "c_UMG_Horde_ReadyPanel:UpdateCurDungeonRewardInfo   get P_HordeTable Info Failed By  DungeonId:%d", DungeonId)
    return false
  end
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
  if not DungeonsTableInfo then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonId, nil, "c_UMG_Horde_ReadyPanel:UpdateCurDungeonRewardInfo get P_RepeatableDungeonsTable Info Failed By DungeonId:%d", DungeonId)
    return false
  end
  if not self.RepeatableDungeonSystemModule then
    return
  end
  local KillCount, StarAward = self.RepeatableDungeonSystemModule:GetZombieWaveKillCountAndStarAward(DungeonId)
  self.StarAward = StarAward
  self:SetWidgetLuaBindingLocalizedText("Ready_SRichTextHighestScore", 1930100006, nil, KillCount)
  local RepeatReward, FirstPassReward = 0, 0
  for i = 1, 3 do
    local RewardShow, FirstPassRewardShow
    if P_HordeTableInfo.CommonDrop then
      RewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(P_HordeTableInfo.CommonDrop[i])
    end
    if P_HordeTableInfo.FirstDrop then
      FirstPassRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(P_HordeTableInfo.FirstDrop[i])
    end
    local ItemID, ItemNum = 0, 0
    if RewardShow and RewardShow[1] then
      ItemID, ItemNum = RewardShow[1]:match("^(.-)=(.*)$")
      self.RewardIdIntTab[i] = {
        ID = tonumber(ItemID),
        Num = tonumber(ItemNum)
      }
      RepeatReward = RepeatReward + 1
    end
    if FirstPassRewardShow and FirstPassRewardShow[1] then
      ItemID, ItemNum = FirstPassRewardShow[1]:match("^(.-)=(.*)$")
      self.RewardIdFistIntTab[i] = {
        ID = tonumber(ItemID),
        Num = tonumber(ItemNum)
      }
      FirstPassReward = FirstPassReward + 1
    end
  end
  if RepeatReward > 0 then
    self.WidgetBP.RepeatRewardList:BP_SetListItems(RepeatReward)
    self:SetWidgetLuaBindingValue("Ready_BoxRepeatRewardVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Ready_BoxRepeatRewardVisi", UE.ESlateVisibility.Collapsed)
  end
  if FirstPassReward > 0 then
    self.WidgetBP.FirstRewardsList:BP_SetListItems(FirstPassReward)
    self:SetWidgetLuaBindingValue("Ready_BoxFirstRewardVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Ready_BoxFirstRewardVisi", UE.ESlateVisibility.Collapsed)
  end
  local StarProgressVal1, StarProgressVal2, StarProgressVal3 = 0, 0, 0
  local StarIconStateVal1, StarIconStateVal2, StarIconStateVal3 = 0, 0, 0
  if StarAward < 1 then
    StarProgressVal1 = KillCount / P_HordeTableInfo.KillConditon[1]
  elseif StarAward < 2 then
    StarProgressVal1 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[1]
    StarProgressVal2 = KillCount / (P_HordeTableInfo.KillConditon[2] - P_HordeTableInfo.KillConditon[1])
    StarIconStateVal1 = 1
  elseif StarAward < 3 then
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    KillCount = KillCount - P_HordeTableInfo.KillConditon[2]
    StarProgressVal3 = KillCount / (P_HordeTableInfo.KillConditon[3] - P_HordeTableInfo.KillConditon[2])
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
  else
    StarProgressVal1 = 1
    StarProgressVal2 = 1
    StarProgressVal3 = 1
    StarIconStateVal1 = 1
    StarIconStateVal2 = 1
    StarIconStateVal3 = 1
  end
  self:SetWidgetLuaBindingValue("StarProgress1_Percent", StarProgressVal1)
  self:SetWidgetLuaBindingValue("StarProgress2_Percent", StarProgressVal2)
  self:SetWidgetLuaBindingValue("StarProgress3_Percent", StarProgressVal3)
  local KillConditon = P_HordeTableInfo.KillConditon
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", tostring(KillConditon[3]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", tostring(KillConditon[1]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", tostring(KillConditon[2]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", tostring(KillConditon[3]))
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_StateSwitch_ActiveWidgetIndex", StarIconStateVal1)
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_StateSwitch_ActiveWidgetIndex", StarIconStateVal2)
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_StateSwitch_ActiveWidgetIndex", StarIconStateVal3)
end

function c_UMG_Horde_ReadyPanel:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
  self.PossibleEnemyTab = {}
  local EnemyLen = 0
  if DungeonsClientTabInfo.PossibleEnemy then
    EnemyLen = #DungeonsClientTabInfo.PossibleEnemy
    if EnemyLen > 0 then
      for i = 1, EnemyLen do
        self.PossibleEnemyTab[i] = DungeonsClientTabInfo.PossibleEnemy[i]
      end
    end
  else
    _SP.Logger.Log("c_UMG_Horde_ReadyPanel:UpdateCurDungeonEnemyInfo: Table  C_RepeatableDungeonsClientTable Get  PossibleEnemy Data is nil ")
  end
  if EnemyLen > 0 then
    self:SetWidgetLuaBindingValue("Ready_BoxEnemyVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Ready_BoxEnemyVisi", UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.UniFallViewEnemy:BP_SetListItems(EnemyLen)
end

function c_UMG_Horde_ReadyPanel:RefreshEnemyList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EnemyIdInt = self.PossibleEnemyTab[IndexNum]
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterSubModule then
    local MonsterInfo = BattleMonsterSubModule:GetMonsterInfoByInstanceID(EnemyIdInt)
    if MonsterInfo then
      local HeadIconConfigIconPath = BattleMonsterSubModule:GetMonsterIconPathByIconID(MonsterInfo.IconID)
      if HeadIconConfigIconPath then
        self.IconLoader:LoadIcon(HeadIconConfigIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallViewEnemy, IndexNum, "ImgAvatar")
      end
      local LvTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010600014)
      LvTextStr = LvTextStr .. ":"
      itemWidget.TextLevel:SetText(LvTextStr)
      local LvStr = tostring(BattleMonsterSubModule:GetBattleMonsterFinalLevel(EnemyIdInt))
      itemWidget.TextLevelNum:SetText(LvStr)
      if MonsterInfo.ElementResistance then
        local TempVarInt = MonsterInfo.ElementResistance[1]
        if TempVarInt then
          local CharacterElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, TempVarInt)
          if CharacterElementInfo and CharacterElementInfo.ElementIconColor then
            self.IconLoader:LoadIcon(CharacterElementInfo.ElementIconColor, self, self.OnListLoadIcon, self.WidgetBP.UniFallViewEnemy, IndexNum, "ImgProperty")
          end
        end
      end
      local MonsterTier = BattleMonsterSubModule:GetMonsterTypeByInstanceID(EnemyIdInt)
      if MonsterTier then
        itemWidget.MonsterTierMarkSwit:SetActiveWidgetIndex(MonsterTier - 1)
      end
    end
  else
    _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel:RefreshEnemyList : BattleMonsterSubModule is nil   EnemyId:%d", EnemyIdInt)
  end
end

function c_UMG_Horde_ReadyPanel:ReleasedEnemyList(delegateID, itemIndex, itemWidget)
end

function c_UMG_Horde_ReadyPanel:RefreshFirstRewardsList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdFistIntTab[IndexNum]
  if RewardIdIntTab then
    local args = {
      bShowMarkers = false,
      bShowItemNum = RewardIdIntTab.Num > 0,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget.UMG_Common_Item, RewardIdIntTab.ID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
    if RewardIdIntTab.Num > 0 then
      local NumStr = tostring(RewardIdIntTab.Num)
      itemWidget.UMG_Common_Item.TextBlock_ItemNum:SetText(NumStr)
    end
    if IndexNum <= self.StarAward then
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.BindTab_RewardFirstList[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstList[IndexNum])
    end
    if self.FirstRewardItemHoveredBindID[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.FirstRewardItemHoveredBindID[IndexNum])
    end
    self.BindTab_RewardFirstList[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnClicked_FirstRewardListChild, IndexNum)
    self.FirstRewardItemHoveredBindID[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnHovered, self, self.OnRewardItemHovered, IndexNum, true)
  end
end

function c_UMG_Horde_ReadyPanel:ReleasedFirstRewardsList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  if self.BindTab_RewardFirstList[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstList[IndexNum])
    self.BindTab_RewardFirstList[IndexNum] = nil
  end
  if self.FirstRewardItemHoveredBindID[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.FirstRewardItemHoveredBindID[IndexNum])
    self.FirstRewardItemHoveredBindID[IndexNum] = nil
  end
end

function c_UMG_Horde_ReadyPanel:RefreshRepeatRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdIntTab[IndexNum]
  if RewardIdIntTab then
    local args = {
      bShowMarkers = false,
      bShowItemNum = RewardIdIntTab.Num > 0,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget.UMG_Common_Item, RewardIdIntTab.ID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
    if RewardIdIntTab.Num > 0 then
      local NumStr = tostring(RewardIdIntTab.Num)
      itemWidget.UMG_Common_Item.TextBlock_ItemNum:SetText(NumStr)
    end
    itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.BindTab_RewardList[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardList[IndexNum])
    end
    if self.RewardItemHoveredBindID[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemHoveredBindID[IndexNum])
    end
    self.BindTab_RewardList[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnClicked_RewardListChild, IndexNum)
    self.RewardItemHoveredBindID[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnHovered, self, self.OnRewardItemHovered, IndexNum, false)
  end
end

function c_UMG_Horde_ReadyPanel:ReleasedRepeatRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  if self.BindTab_RewardList[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardList[IndexNum])
    self.BindTab_RewardList[IndexNum] = nil
  end
  if self.RewardItemHoveredBindID[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemHoveredBindID[IndexNum])
    self.RewardItemHoveredBindID[IndexNum] = nil
  end
end

function c_UMG_Horde_ReadyPanel:OnRewardItemHovered(delegateID, index, bFirst)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bFirst then
    self.FirstHoverItemIndex = index
    self.HoverItemIndex = nil
  else
    self.FirstHoverItemIndex = nil
    self.HoverItemIndex = index
  end
end

function c_UMG_Horde_ReadyPanel:OnClicked_FirstRewardListChild(delegateID, SelectIndex)
  self:OnClickedRewardItem(self.RewardIdFistIntTab, SelectIndex)
end

function c_UMG_Horde_ReadyPanel:OnClicked_RewardListChild(delegateID, SelectIndex)
  self:OnClickedRewardItem(self.RewardIdIntTab, SelectIndex)
end

function c_UMG_Horde_ReadyPanel:OnClickedRewardItem(RewardIdTab, SelectIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local Len = #RewardIdTab
  if Len > 0 then
    local ItemListIdsV = {}
    local ItemNumListV = {}
    for i = 1, Len do
      ItemListIdsV[i] = RewardIdTab[i].ID
      if ItemNumListV then
        if RewardIdTab[i].Num > 0 then
          ItemNumListV[i] = RewardIdTab[i].Num
        else
          ItemNumListV = nil
        end
      end
    end
    local args = {
      ItemListIds = ItemListIdsV,
      CurClickIndex = SelectIndex,
      ItemNumList = ItemNumListV
    }
    self.PopupSystem:OnShowPropsTips(args, "UMG_Horde_ReadyPanel")
  end
end

function c_UMG_Horde_ReadyPanel:OnClicked_CloseButton()
  self.SysDungeonsReadyUI:CloseThisWidget()
end

function c_UMG_Horde_ReadyPanel:OnClicked_EnterButton()
  self.SysDungeonsReadyUI:EnterFight()
end

function c_UMG_Horde_ReadyPanel:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Horde_ReadyPanel:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Horde_ReadyPanel:OnInputDeviceChanged(deviceType)
  if 2 ~= deviceType then
    self.FirstHoverItemIndex = nil
    self.HoverItemIndex = nil
    _SP.UIManager:ResetCurrentNavigationView()
  end
end

function c_UMG_Horde_ReadyPanel:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnClicked_CloseButton()
  return true
end

function c_UMG_Horde_ReadyPanel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:OnClicked_EnterButton()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
      self:OnClickedRewardItem(self.RewardIdFistIntTab, 1)
      return true
    end
  end
  return false
end

function c_UMG_Horde_ReadyPanel:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_Horde_ReadyPanel:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Horde_ReadyPanel:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_Horde_ReadyPanel
