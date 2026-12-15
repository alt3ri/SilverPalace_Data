local c_UMG_DungeonLevelSelectUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonLevelSelectUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LvSelect_DungeonGroupName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DevicePlatformIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    LvSelect_LimitCountTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_Desc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_PropertyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_EntryNameTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_EnemyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_RewardTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_FirstRewardTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_ReRewardTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_CostTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_BoxCostVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelect_BoxRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelectFirstRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelect_RepeatRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelect_ShopBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelect_ShopBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_GoBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LvSelect_BoxEntryVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LvSelect_EntryDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    OverlayLevelVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextRecommendLevel = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysRepeatableDungeonsUI = self:GetSubModuleSystem("DungeonLevelSelectUI")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.BindTab_LvList = {}
  self.BindTab_RewardList = {}
  self.BindTab_RewardHoverList = {}
  self.BindTab_RewardUnhoverList = {}
  self.BindTab_RewardFirstList = {}
  self.BindTab_RewardFirstHoverList = {}
  self.BindTab_RewardFirstUnhoverList = {}
  self.PossibleEnemyTab = {}
  self.RewardIdIntTab = {}
  self.RewardIdFistIntTab = {}
  self.CurLvWidgetIndex = 0
  self.IsFirstRewardCompleted = false
  self.PanelLeft = self.WidgetBP.PanelLeft_PC
  self.PanelRight = self.WidgetBP.PanelRight_PC
  self:SetWidgetLuaBindingValue("DevicePlatformIndex", 0)
  self.bindId0 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.PanelLeft.UniFallView.BP_OnEntryInitialized, self, self.RefreshSelectBtnList)
  self.bindId1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.PanelRight.UniFallViewReward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  self.bindId2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.PanelRight.UMG_BtnChallenge.Button.OnClicked, self, self.ButtonChallenge_OnButtonClicked)
  self.bindId3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.PanelRight.FirstRewardsList.BP_OnEntryInitialized, self, self.RefreshFirstRewardList)
  self.bindId4 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.PanelRight.UniFallViewEnemy.BP_OnEntryInitialized, self, self.RefreshEnemyList)
  self.OnEntryReleasedHandle_EntryBtn = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.PanelLeft.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased_EntryBtn)
  self.SysRepeatableDungeonsUI.Delegate_UpdateInfoBySysControl:Bind(self, self.UpdateInfoBySysControl)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("LvSelect_PropertyTitle", 1010600034)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_EntryNameTitle", 1010600046)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_EnemyTitle", 1010600047)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_RewardTitle", 1010600016)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_FirstRewardTitle", 1010600048)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_ReRewardTitle", 1010600055)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_CostTitle", 1010600017)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_GoBtnText", 1010600029)
  self:SetWidgetLuaBindingLocalizedText("LvSelect_ShopBtnText", 1040000008)
  self.RedDotHandleMap = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_DungeonLevelSelectUI_Main:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId0)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId4)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle_EntryBtn)
  for _, v in pairs(self.BindTab_LvList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardHoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardUnhoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstHoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstUnhoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.SysRepeatableDungeonsUI.Delegate_UpdateInfoBySysControl:UnBind()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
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
end

function c_UMG_DungeonLevelSelectUI_Main:OnShow()
  self.IsOpenState = true
  self.PanelRight.BoxProperty:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateCurDungeonGroupInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
    if itemData and itemData.Icon then
      self.SysRepeatableDungeonsUI:SetIconAsync(itemData.Icon, self, self.PanelRight, "ImgCost")
    end
  end
  local VitalityCost = self.SysRepeatableDungeonsUI:GetCurTypeVitalityCost()
  if VitalityCost > 0 then
    local VitalityCostStr = tostring(VitalityCost)
    self.PanelRight.TextCost:SetText(VitalityCostStr)
    self:UpdateStaminaColor()
  else
    self:SetWidgetLuaBindingValue("LvSelect_BoxCostVisi", UE.ESlateVisibility.Collapsed)
  end
  self:RefreshDungeonLimitText()
  if self.RedDotUIModule then
    local DungeonsGroupTabInfo = self.SysRepeatableDungeonsUI:GetCurDungeonGroupInfo()
    if DungeonsGroupTabInfo and DungeonsGroupTabInfo.ID then
      self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, {
        DungeonsGroupTabInfo.ID
      })
    end
  end
  self.popup = self:GetOtherSubModule("Popup")
  self:SetShowStaminaCurrency()
  self.PanelLeft.UniFallView:BP_ScrollItemIntoView(self.CurLvWidgetIndex - 1)
  _SP.UIManager:SetNextNavigationTo(self.PanelLeft.UniFallView, self.CurLvWidgetIndex - 1)
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateStaminaColor()
  local VitalityCost = self.SysRepeatableDungeonsUI:GetCurTypeVitalityCost()
  local CurVitality = _SP.NetWork:GetStaminaCur()
  local TempSlateColor = UE.FSlateColor()
  if VitalityCost <= CurVitality then
    TempSlateColor.SpecifiedColor = _SP.UIUtil.HexToFLinearColor("#EFEFEFFF")
  else
    TempSlateColor.SpecifiedColor = _SP.UIUtil.HexToFLinearColor("#730F0CFF")
  end
  self.PanelRight.TextCost:SetColorAndOpacity(TempSlateColor)
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateOpenShopBtn(GroupId)
  if 20300 == GroupId then
    self:SetWidgetLuaBindingValue("LvSelect_ShopBtnVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("LvSelect_ShopBtnVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:SetShowStaminaCurrency()
  local DungeonsGroupTabInfo = self.SysRepeatableDungeonsUI:GetCurDungeonGroupInfo()
  if DungeonsGroupTabInfo and DungeonsGroupTabInfo.bHidden then
  else
    self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnChangedStamina)
  end
  self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_TopInfo_Group)
  if not self.TopInfoController or DungeonsGroupTabInfo and DungeonsGroupTabInfo.bHidden then
  else
    self.TopInfoController:SetCurrencyInfoList({
      {ItemID = 770003, bShowAddButton = true}
    })
  end
end

function c_UMG_DungeonLevelSelectUI_Main:JudgeNewLvPopUp(GroupID)
  local ReVal, LatestDungeonIndex = self.SysRepeatableDungeonsUI:HasNewDungeonLevel(GroupID)
  if ReVal then
    local DungeonPopUpLua = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_DungeonLevelSelectUI_Popup")
    if DungeonPopUpLua then
      local IconPath = self.SysRepeatableDungeonsUI:GetCurGroupIconPath()
      if IconPath and "" ~= IconPath then
        DungeonPopUpLua:InitData(LatestDungeonIndex, IconPath)
        self.ViewModel:OpenWidget("UMG_DungeonLevelSelectUI_Popup")
      end
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main:RefreshDungeonLimitText()
  local LimitType, LimitCountAll = self.SysRepeatableDungeonsUI:GeDungeonLimitData()
  if LimitCountAll > 0 then
    local CurDungeonId = self.SysRepeatableDungeonsUI:GetCurDungeonID()
    local CurDungeonsTypeInst = self.SysRepeatableDungeonsUI:GetCurDungeonTypeInstByID(CurDungeonId)
    local CurDungeonTypeLimitData = self.RepeatableDungeonSystemModule:GetDungeonTypeInstData(CurDungeonsTypeInst)
    if not CurDungeonTypeLimitData then
      _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main:RefreshDungeonLimitText : _SP.ModuleManager.CurrentModule.SubModules.DungeonSystem GetDungeonTypeInstData(CurDungeonsType) is nil")
      return
    end
    self.PanelLeft.BoxLimitCountTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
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
    self:SetWidgetLuaBindingLocalizedText("LvSelect_LimitCountTips", TextLimitCountTransID, nil, CurChallengeCount, LimitCountAll)
  else
    self.PanelLeft.BoxLimitCountTips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:RefreshSelectBtnList(delegateID, itemIndex, itemWidget)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local IndexNum = itemIndex + 1
  local CurDungeonListData = self.SysRepeatableDungeonsUI:GetDungeonListData()
  if not CurDungeonListData[IndexNum] then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", nil, nil, "c_UMG_DungeonLevelSelectUI_Main:RefreshSelectBtnList: GetDungeonListData info is nil   DataIndex:%d", IndexNum)
    return
  end
  local DungeonId = CurDungeonListData[IndexNum][1]
  local DungeonDifficult = CurDungeonListData[IndexNum][3]
  if self.RedDotUIModule then
    self.RedDotHandleMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonID_New, itemWidget.UMG_Common_RedDot, DungeonId)
  end
  if DungeonId == self.SysRepeatableDungeonsUI:GetCurDungeonID() then
    itemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    itemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.SysRepeatableDungeonsUI:IsDungeonUnLock(DungeonId) then
    itemWidget.ImgLock:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.BoxNormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.BoxLocked:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.BoxText:SetRenderOpacity(1)
    itemWidget.Switcher_DangerBoss:SetRenderOpacity(1)
  else
    itemWidget.ImgLock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.BoxNormal:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.BoxLocked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.BoxText:SetRenderOpacity(0.6)
    itemWidget.Switcher_DangerBoss:SetRenderOpacity(0.6)
  end
  self:SetSelectBtnWidgetColor(itemWidget, DungeonDifficult)
  local DungeonsClientTabInfo = DungeonsClientTab[DungeonId]
  if DungeonsClientTabInfo then
    if 99 == DungeonDifficult and DungeonsClientTabInfo.PossibleEnemy then
      local EnemyIdInt = DungeonsClientTabInfo.PossibleEnemy[1]
      if EnemyIdInt then
        local BattleMonster = self:GetOtherSubModule("BattleMonsterSubModule")
        if BattleMonster then
          local MonsterInfo = BattleMonster:GetMonsterInfoByInstanceID(EnemyIdInt)
          local HeadIconConfigIconPath = MonsterInfo and BattleMonster:GetMonsterIconPathByIconID(MonsterInfo.IconID)
          if HeadIconConfigIconPath then
            self.SysRepeatableDungeonsUI:SetIconAsync(HeadIconConfigIconPath, self, itemWidget, "Img_BossAvatar")
          end
        end
      end
    end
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
    self.SysRepeatableDungeonsUI:SetIconAsync(ImgNumPath, self, itemWidget, "ImgNum")
  end
  if self.BindTab_LvList[itemWidget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_LvList[itemWidget])
  end
  self.BindTab_LvList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn.OnClicked, self, self.OnClicked_LvListChild, IndexNum, DungeonId)
end

function c_UMG_DungeonLevelSelectUI_Main:OnEntryReleased_EntryBtn(DelegateID, index, Widget)
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotHandleMap[index]
    if RedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
      self.RedDotHandleMap[index] = nil
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main:SetSelectBtnWidgetColor(BtnWidget, DungeonDifficult)
  local LinearColor
  local Switcher_DangerBossIndex = DungeonDifficult
  if 1 == DungeonDifficult then
    LinearColor = _SP.UIUtil.HexToFLinearColor("#DCDCDCFF")
  elseif 2 == DungeonDifficult then
    LinearColor = _SP.UIUtil.HexToFLinearColor("#B83229FF")
  elseif 3 == DungeonDifficult then
    LinearColor = _SP.UIUtil.HexToFLinearColor("#FF0706FF")
  elseif 99 == DungeonDifficult then
    LinearColor = _SP.UIUtil.HexToFLinearColor("#FF0706FF")
    Switcher_DangerBossIndex = 4
  else
    Switcher_DangerBossIndex = 1
  end
  if LinearColor then
    BtnWidget.ImgNum:SetColorAndOpacity(LinearColor)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    BtnWidget.Text_LevelTitle:SetColorAndOpacity(SlateColor)
  end
  BtnWidget.Switcher_DangerBoss:SetActiveWidgetIndex(Switcher_DangerBossIndex - 1)
end

function c_UMG_DungeonLevelSelectUI_Main:OnHidden()
  self.IsOpenState = false
  if self.RedDotUIModule then
    local DungeonListData = self.SysRepeatableDungeonsUI:GetDungeonListData()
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
  self.ViewModel:CloseWidget("UMG_DungeonLevelSelectUI_Popup")
  self.HasUniFallViewReward = false
  self.HasFirstRewardsList = false
  self.HoverFirstRewardIndex = nil
  self.HoverRewardIndex = nil
  if self.OnStaminaCurChangeBindID then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
end

function c_UMG_DungeonLevelSelectUI_Main:OnClicked_LvListChild(delegateID, IndexNum, DungeonId)
  local CurDungeonId = self.SysRepeatableDungeonsUI:GetCurDungeonID()
  if CurDungeonId == DungeonId then
    return
  end
  local CurItemWidget = self.PanelLeft.UniFallView:GetEntryWidgetFromItem(IndexNum - 1)
  if CurItemWidget then
    CurItemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    return
  end
  if CurDungeonId > 0 then
    local ItemWidget = self.PanelLeft.UniFallView:GetEntryWidgetFromItem(self.CurLvWidgetIndex - 1)
    if ItemWidget then
      ItemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.SysRepeatableDungeonsUI:ChoseDifficultLevel(DungeonId)
  self.CurLvWidgetIndex = IndexNum
  self:UpdateCurDungeonIdInfo(DungeonId)
  self:PlayAnimation("Common_Right_In")
  self.SysRepeatableDungeonsUI:OnGuideAction("AbyssDungeonGuide_Step5")
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonID_New, {DungeonId})
  end
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonGroupInfo()
  local DungeonsGroupTabInfo = self.SysRepeatableDungeonsUI:GetCurDungeonGroupInfo()
  if DungeonsGroupTabInfo then
    self:UpdateOpenShopBtn(DungeonsGroupTabInfo.ID)
    local DungeonGroupNameStr = _SP.MultiLanguageManager:GetLanguageTransData(DungeonsGroupTabInfo.DungeonGroupName)
    self.WidgetBP.DungeonGroupName:SetText(DungeonGroupNameStr)
    self:SetWidgetLuaBindingLocalizedText("LvSelect_GoBtnText", DungeonsGroupTabInfo.ButtonTextID)
    local CurDungeonListData = self.SysRepeatableDungeonsUI:GetDungeonListData()
    local DungeonListLen = #CurDungeonListData
    if DungeonListLen > 0 then
      self.CurLvWidgetIndex = self.SysRepeatableDungeonsUI:RefreshDungeonUnLockState()
      if not CurDungeonListData[self.CurLvWidgetIndex] then
        _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main:RefreshSelectBtnList: GetDungeonListData info is nil   DataIndex:%d", self.CurLvWidgetIndex)
        return
      end
      local CurDungeonId = CurDungeonListData[self.CurLvWidgetIndex][1]
      self.SysRepeatableDungeonsUI:ChoseDifficultLevel(CurDungeonId)
      self:UpdateCurDungeonIdInfo(CurDungeonId)
      self:JudgeNewLvPopUp(DungeonsGroupTabInfo.ID)
    end
    self.PanelLeft.UniFallView:BP_SetListItems(DungeonListLen)
    self.PanelLeft.UniFallView:PlayAnimationByOrder(0.02)
    if DungeonsGroupTabInfo.bHidden then
      self.PanelLeft:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("OverlayLevelVisibility", DungeonsGroupTabInfo.bHidden and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    self:UpdateOpenShopBtn()
  end
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonIdInfo(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local DungeonsGroupTabInfo = self.SysRepeatableDungeonsUI:GetCurDungeonGroupInfo() or {}
  local IsExistReward = false
  local DungeonsClientTabInfo = DungeonsClientTab[DungeonId]
  if DungeonsClientTabInfo then
    self:SetWidgetLuaBindingLocalizedText("LvSelect_Title", DungeonsClientTabInfo.DungeonName)
    self:SetWidgetLuaBindingLocalizedText("LvSelect_Desc", DungeonsClientTabInfo.DungeonDesc)
    if DungeonsClientTabInfo.BuffText then
      self:SetWidgetLuaBindingValue("LvSelect_BoxEntryVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("LvSelect_EntryDesc", DungeonsClientTabInfo.BuffText)
    else
      self:SetWidgetLuaBindingValue("LvSelect_BoxEntryVisi", UE.ESlateVisibility.Collapsed)
    end
    self:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
    IsExistReward = self:UpdateCurDungeonRewardInfo(DungeonId)
    self:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
    if DungeonsClientTabInfo.BackgroundPic and DungeonsClientTabInfo.BackgroundPic ~= "" then
      self.SysRepeatableDungeonsUI:SetIconAsync(DungeonsClientTabInfo.BackgroundPic, self, self.WidgetBP, "Image_background")
    end
  end
  IsExistReward = self:UpdateCurDungeonFirstRewardInfo(DungeonId) or IsExistReward
  if IsExistReward then
    self:SetWidgetLuaBindingValue("LvSelect_BoxRewardVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("LvSelect_BoxRewardVisi", UE.ESlateVisibility.Collapsed)
  end
  if self.SysRepeatableDungeonsUI:IsDungeonUnLock(DungeonId) then
    self.PanelRight.BtnChallengeSwit:SetActiveWidgetIndex(0)
    local VitalityCost = self.SysRepeatableDungeonsUI:GetCurTypeVitalityCost()
    if VitalityCost > 0 then
      self:SetWidgetLuaBindingValue("LvSelect_BoxCostVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self.PanelRight.BtnChallengeSwit:SetActiveWidgetIndex(1)
    local P_DungeonsTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
    local global_event_module = self:GetOtherSubModule("GlobalEvent")
    local trans_id, params
    if nil ~= global_event_module then
      trans_id, params = global_event_module:GetUnlockConditionUnFinishDesc(P_DungeonsTab[DungeonId].UnlockCondition, true)
    end
    if trans_id then
      local description = _SP.MultiLanguageManager:GetLanguageTransData(trans_id)
      if type(params) == "table" and #params > 0 then
        description = UE.USPFunctionLibrary.FormatText_CPP(description, table.unpack(params))
      end
      self.PanelRight.TextDisChallengeDes:SetText(description)
    else
      _SP.Logger.LogCfgError("P_UnlockConditionTable", P_DungeonsTab[DungeonId].UnlockCondition, "UnFinishDesc", "c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonIdInfo: Table  P_UnlockConditionTable Get Data is nil   DungeonId:%d", DungeonId)
    end
    self:SetWidgetLuaBindingValue("LvSelect_BoxCostVisi", UE.ESlateVisibility.Collapsed)
  end
  if DungeonsGroupTabInfo.bHidden then
    self:SetWidgetLuaBindingValue("LvSelect_BoxCostVisi", UE.ESlateVisibility.Collapsed)
    if DungeonsClientTabInfo then
      self:SetWidgetLuaBindingLocalizedText("TextRecommendLevel", DungeonsGroupTabInfo.ButtonUpperTextID, nil, DungeonsClientTabInfo.RecommendLevel)
    end
  end
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonRewardInfo(DungeonId)
  for _, v in pairs(self.BindTab_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardList = {}
  for _, v in pairs(self.BindTab_RewardHoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardHoverList = {}
  for _, v in pairs(self.BindTab_RewardUnhoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_RewardUnhoverList = {}
  self.RewardIdIntTab = {}
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
  local RewardShow = DungeonsTableInfo and _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DungeonsTableInfo.RewardDrop and DungeonsTableInfo.RewardDrop[1])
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
    self:SetWidgetLuaBindingValue("LvSelect_RepeatRewardVisi", UE.ESlateVisibility.Collapsed)
    return false
  else
    self:SetWidgetLuaBindingValue("LvSelect_RepeatRewardVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self.PanelRight.UniFallViewReward:BP_SetListItems(RewardIdIntTabLen)
    self.HasUniFallViewReward = true
    return true
  end
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonFirstRewardInfo(DungeonId)
  for _, v in pairs(self.BindTab_RewardFirstList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstHoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_RewardFirstUnhoverList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.IsFirstRewardCompleted = false
  if self.RepeatableDungeonSystemModule then
    self.IsFirstRewardCompleted = not self.RepeatableDungeonSystemModule:IsDungeonFirstPass(DungeonId)
  end
  self.BindTab_RewardFirstList = {}
  self.BindTab_RewardFirstHoverList = {}
  self.BindTab_RewardFirstUnhoverList = {}
  self.RewardIdFistIntTab = {}
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
  if DungeonsTableInfo and DungeonsTableInfo.FirstPassRewardDrop then
    local FirstPassRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DungeonsTableInfo.FirstPassRewardDrop)
    if FirstPassRewardShow then
      for _, v in pairs(FirstPassRewardShow) do
        local ItemID, ItemNum = v:match("^(.-)=(.*)$")
        if nil == ItemID then
          _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonFirstRewardInfo FirstPassRewardShow is nil, DungeonID=%q", DungeonId)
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
      self:SetWidgetLuaBindingValue("LvSelectFirstRewardVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self.PanelRight.FirstRewardsList:BP_SetListItems(#self.RewardIdFistIntTab)
      self.HasFirstRewardsList = true
      return true
    else
      self:SetWidgetLuaBindingValue("LvSelectFirstRewardVisi", UE.ESlateVisibility.Collapsed)
      return false
    end
  else
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonFirstRewardInfo: Table P_RepeatableDungeonsTable Get FirstPassRewardDrop Data is nil, DungeonId:%s", tostring(DungeonId))
    self:SetWidgetLuaBindingValue("LvSelectFirstRewardVisi", UE.ESlateVisibility.Collapsed)
    return false
  end
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonEnemyInfo(DungeonsClientTabInfo)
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
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonEnemyInfo: Table  C_RepeatableDungeonsClientTable Get  PossibleEnemy Data is nil ")
  end
  if EnemyLen > 0 then
    self.PanelRight.BoxEnemy:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.PanelRight.BoxEnemy:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.PanelRight.UniFallViewEnemy:BP_SetListItems(EnemyLen)
end

function c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonRecommendAttrInfo(DungeonsClientTabInfo)
  local RecommendAttrLen = 0
  if DungeonsClientTabInfo.RecommendAttr then
    RecommendAttrLen = #DungeonsClientTabInfo.RecommendAttr
    for i = 1, 3 do
      local ImgPropertyName = "ImgProperty" .. tostring(i)
      if i <= RecommendAttrLen then
        local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, DungeonsClientTabInfo.RecommendAttr[i])
        if ElementInfo and ElementInfo.ElementIconColor then
          self.SysRepeatableDungeonsUI:SetIconAsync(ElementInfo.ElementIconColor, self, self.PanelRight, ImgPropertyName)
          self.PanelRight[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self.PanelRight[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      else
        self.PanelRight[ImgPropertyName]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    _SP.Logger.Log("c_UMG_DungeonLevelSelectUI_Main:UpdateCurDungeonRecommendAttrInfo: Table  C_RepeatableDungeonsClientTable Get  RecommendAttr Data is nil")
  end
  if RecommendAttrLen > 0 then
    self.PanelRight.BoxProperty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.PanelRight.BoxProperty:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdIntTab = self.RewardIdIntTab[IndexNum]
  if RewardIdIntTab then
    local args = {
      bShowMarkers = false,
      bShowItemNum = RewardIdIntTab.Num > 0,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget, RewardIdIntTab.ID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
    if RewardIdIntTab.Num > 0 then
      local NumStr = tostring(RewardIdIntTab.Num)
      itemWidget.TextBlock_ItemNum:SetText(NumStr)
    end
    if self.BindTab_RewardList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardList[itemWidget])
    end
    if self.BindTab_RewardHoverList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardHoverList[itemWidget])
    end
    if self.BindTab_RewardUnhoverList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardUnhoverList[itemWidget])
    end
    self.BindTab_RewardList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_OnSele.OnClicked, self, self.OnClicked_RewardListChild, IndexNum, false)
    self.BindTab_RewardHoverList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_OnSele.OnHovered, self, self.OnHovered_RewardListChild, IndexNum)
    self.BindTab_RewardUnhoverList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Button_OnSele.OnUnhovered, self, self.OnUnhovered_RewardListChild, IndexNum)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:RefreshFirstRewardList(delegateID, itemIndex, itemWidget)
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
    if not self.IsFirstRewardCompleted then
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.BindTab_RewardFirstList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstList[itemWidget])
    end
    if self.BindTab_RewardFirstHoverList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstHoverList[itemWidget])
    end
    if self.BindTab_RewardFirstUnhoverList[itemWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardFirstUnhoverList[itemWidget])
    end
    self.BindTab_RewardFirstList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnClicked_RewardListChild, IndexNum, true)
    self.BindTab_RewardFirstHoverList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnHovered, self, self.OnHovered_FirstRewardListChild, IndexNum)
    self.BindTab_RewardFirstUnhoverList[itemWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnUnhovered, self, self.OnUnhovered_FirstRewardListChild, IndexNum)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:RefreshEnemyList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EnemyIdInt = self.PossibleEnemyTab[IndexNum]
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterSubModule then
    _SP.Logger.LogError("c_UMG_DungeonLevelSelectUI_Main:RefreshEnemyList error! can not find BattleMonsterSubModule! delegateID is %q, itemIndex is %q, itemWidget is %s", tostring(itemWidget.WidgetName))
    return
  end
  local MonsterInfo = BattleMonsterSubModule:GetMonsterInfoByInstanceID(EnemyIdInt)
  if MonsterInfo then
    local HeadIconConfigIconPath = BattleMonsterSubModule:GetMonsterIconPathByIconID(MonsterInfo.IconID)
    if HeadIconConfigIconPath then
      self.SysRepeatableDungeonsUI:SetIconAsync(HeadIconConfigIconPath, self, itemWidget, "ImgAvatar")
    end
    if not self.MonsterLevel then
      if nil ~= BattleMonsterSubModule then
        self.MonsterLevel = BattleMonsterSubModule:GetBattleMonsterFinalLevel(EnemyIdInt)
      else
        self.MonsterLevel = 0
        _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main:RefreshEnemyList : BattleMonsterSubModule is nil   EnemyId:%d", EnemyIdInt)
      end
    end
    local LvTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010600014)
    LvTextStr = LvTextStr .. ":"
    itemWidget.TextLevel:SetText(LvTextStr)
    local LvStr = tostring(self.MonsterLevel)
    itemWidget.TextLevelNum:SetText(LvStr)
    local ImgPropertyVisi = false
    if MonsterInfo.ElementResistance then
      local TempVarInt = MonsterInfo.ElementResistance[1]
      if TempVarInt then
        local CharacterElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, TempVarInt)
        if CharacterElementInfo and CharacterElementInfo.ElementIconColor then
          self.SysRepeatableDungeonsUI:SetIconAsync(CharacterElementInfo.ElementIconColor, self, itemWidget, "ImgProperty")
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

function c_UMG_DungeonLevelSelectUI_Main:UpdateInfoBySysControl()
  self:UpdateCurDungeonGroupInfo()
  local CurDungeonId = self.SysRepeatableDungeonsUI:GetCurDungeonID()
  self:UpdateCurDungeonIdInfo(CurDungeonId)
end

function c_UMG_DungeonLevelSelectUI_Main:OnClicked_RewardListChild(delegateID, SelectIndex, IsFirstReward)
  if not self.IsOpenState then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main : Popup is nil")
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

function c_UMG_DungeonLevelSelectUI_Main:OnHovered_RewardListChild(delegateID, index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.HoverRewardIndex = index
    self.HoverFirstRewardIndex = nil
  end
end

function c_UMG_DungeonLevelSelectUI_Main:OnUnhovered_RewardListChild(delegateID, index)
end

function c_UMG_DungeonLevelSelectUI_Main:OnHovered_FirstRewardListChild(delegateID, index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.HoverFirstRewardIndex = index
    self.HoverRewardIndex = nil
  end
end

function c_UMG_DungeonLevelSelectUI_Main:OnUnhovered_FirstRewardListChild(delegateID, index)
end

function c_UMG_DungeonLevelSelectUI_Main:ButtonChallenge_OnButtonClicked()
  if not self.IsOpenState then
    return
  end
  local CurDungeonID = self.SysRepeatableDungeonsUI:GetCurDungeonID()
  self.RepeatableDungeonSystemModule:CheckEnterDungeonCondition(CurDungeonID, true, true)
  self.SysRepeatableDungeonsUI:OnGuideAction("AbyssDungeonGuide_Step6")
end

function c_UMG_DungeonLevelSelectUI_Main:BtnClose_OnButtonClicked()
  if not self.IsOpenState then
    return
  end
  self.IsOpenState = false
  self:TrackOnClose()
  self.SysRepeatableDungeonsUI:CloseThisWidget()
end

function c_UMG_DungeonLevelSelectUI_Main:Btn_ShopBtn_OnButtonClicked()
  if not self.IsOpenState then
    return
  end
  local ShopModule = _SP.ModuleManager.CurrentModule.SubModules.ShopModule
  if ShopModule then
    local ShopID = 199
    ShopModule:OpenShop(ShopID)
  end
end

function c_UMG_DungeonLevelSelectUI_Main:OnChangedStamina(curStamina)
  self:UpdateStaminaColor()
end

function c_UMG_DungeonLevelSelectUI_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self.PanelRight.Game_consoles02_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.PanelLeft.Game_Down:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.PanelRight.Game_consoles02_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.PanelLeft.Game_Down:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.HoverFirstRewardIndex = nil
    self.HoverRewardIndex = nil
  end
end

function c_UMG_DungeonLevelSelectUI_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:OnKeyEventY()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
      self:OnClicked_RewardListChild(-1, 1, self.HasFirstRewardsList)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:OnKeyEventBack()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down and self.ViewModel.LvSelect_ShopBtnVisi == UE.ESlateVisibility.SelfHitTestInvisible then
      self:Btn_ShopBtn_OnButtonClicked()
    end
  end
  return false
end

function c_UMG_DungeonLevelSelectUI_Main:OnKeyEventY()
  self:ButtonChallenge_OnButtonClicked()
end

function c_UMG_DungeonLevelSelectUI_Main:OnKeyEventBack()
  self:BtnClose_OnButtonClicked()
end

function c_UMG_DungeonLevelSelectUI_Main:TrackOnClose()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Battle_Interface_Leave, event_data)
end

return c_UMG_DungeonLevelSelectUI_Main
