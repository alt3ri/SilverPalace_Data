local characterInfo = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterHUD.ModuleSystem.s_WP_WPHUD_ReactorSystem").characterInfo
local c_UMG_DetectiveGuideUI_DungeonPanel_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DUNGEONTAB_REDDOT_TYPE = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonTab
local REDDOT_CLIENT_CONFIG_TYPE = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.WidgetHandleMap = {}
  self.EntryControllerList = {}
  self.WidgetBPHandleList = {}
  self.WidgetBPTabHandleList = {}
  self.ImageHandleList = {}
  self.RedDotHandleList = {}
  self.bindItem_RewardList = {}
  self.bindItem_RewardListReleaseHandle = {}
  self.ItemAwardClick = {}
  self.BtnGoHandleList = {}
  self.bIsTabLoadedFinish = false
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Level.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Dungeon.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Level.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Dungeon.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Level.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Dungeon.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.MissionCustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Mission.BP_OnEntryInitialized, self, self.OnMissionCustomViewInitialized)
  self.MissionCustomViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Mission.BP_OnEntryReleased, self, self.OnMissionCustomViewReleased)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.DungeonSystem = self:GetSubModuleSystem("DetectiveGuideDungeon")
  if self.DungeonSystem then
    self.DungeonSystem.Delegate_InitDataFinish:Bind(self, self.OnInitDataFinish)
    self.DungeonSystem.Delegate_OnDungeonTabSelected:Bind(self, self.OnDungeonTabSelected)
    self.DungeonSystem.Delegate_MultiRewardActivityDataUpdate:Bind(self, self.OnUpdateTabDoubleRewardTagView)
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.OnStaminaChangeHandle = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnStaminaChange)
  self.CurSelectTabIndex = -1
  self.TabWidget = nil
  self.InitTabID = nil
  self.InitDungeonGroupID = nil
  self.CharacterGuideBook = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnInitialize() PlayerDetailDataModule is nil")
  else
    self.GuideBookMaterialSwitchStateBindID = self.PlayerDetailDataModule:RegisterGuideBookMaterialSwitchStateChangedDelegate(self, self.UpdateGuideBookMaterialSwitchState, true)
  end
  if self.RedDotUIModule then
    self.TabRedDotActiveChangeHandle = self.RedDotUIModule:RegisterRedDotNodeActiveChange(self, self.OnTabRedDotActiveChange)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnUnInitialize()
  if self.OnStaminaChangeHandle then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaChangeHandle)
    self.OnStaminaChangeHandle = nil
  end
  for _, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self:UnInitAwardItemListHandle()
  for key, Itemvalue in pairs(self.ItemAwardClick) do
    for key, value in pairs(Itemvalue) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.ItemAwardClick = {}
  for _, Handle in pairs(self.BtnGoHandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.BtnGoHandleList = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.GuideBookMaterialSwitchStateBindID then
    self.PlayerDetailDataModule:UnRegisterGuideBookMaterialSwitchStateChangedDelegate(self.GuideBookMaterialSwitchStateBindID)
    self.GuideBookMaterialSwitchStateBindID = nil
  end
  if self.DungeonSystem then
    self.DungeonSystem.Delegate_InitDataFinish:UnBind()
    self.DungeonSystem.Delegate_OnDungeonTabSelected:UnBind()
    self.DungeonSystem.Delegate_MultiRewardActivityDataUpdate:UnBind()
  end
  self:ClearEntryController()
  if self.RedDotUIModule then
    if self.CurSelectTabIndex and self.CurSelectTabIndex > 0 then
      local TabID = self.TabIDList[self.CurSelectTabIndex]
      if TabID then
        local IsTop = self.TabInfoMap[TabID].IsTop
        if not IsTop then
          local DungeonGroupIDList = self.DungeonSystem:GetDungeonGroupIDListByTabID(TabID)
          if DungeonGroupIDList and next(DungeonGroupIDList) then
            self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, DungeonGroupIDList)
          end
        end
      end
    end
    for _, RedDotHandle in pairs(self.RedDotHandleList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
    self.RedDotHandleList = {}
    if self.TabRedDotActiveChangeHandle then
      self.RedDotUIModule:UnRegisterRedDotNodeActiveChange(self.TabRedDotActiveChangeHandle)
      self.TabRedDotActiveChangeHandle = nil
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnShow()
  self.WidgetBP.UMG_DetectiveGuideUI_CharacterGuideBook_SwitchBtn.Text_SwitchTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900154))
  self.WidgetBP.Text_SwitchBtn:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900161))
  self.WidgetBP.Text_None:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900148))
  if self.WidgetBP.Umg_MultipleReward then
    self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.bIsTabLoadedFinish = false
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnHidden()
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  if self.TabWidget then
    self.TabWidget:BP_ClearSelection()
    self.TabWidget = nil
  end
  for _, Handle in pairs(self.RedDotHandleList) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handle)
    end
  end
  self.RedDotHandleList = {}
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:InitializeTab(Widget)
  self.TabWidget = Widget
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryInitialized, self, self.OnEntryInitialized_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryReleased, self, self.OnEntryReleased_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.BP_OnListInitFinished, self, self.OnTabInitFinished)
  local Temp = {}
  for _, ID in pairs(self.TabIDList) do
    local IsTop = self.TabInfoMap[ID].IsTop
    local TempID = IsTop and 1 or 0
    table.insert(Temp, TempID)
  end
  Widget:SetEntryList(Temp)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnInitDataFinish()
  self.TabIDList = self.DungeonSystem:GetAllTabID()
  self.TabInfoMap = self.DungeonSystem:GetAllTabInfoMap()
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnDungeonTabSelected(InTabID, DungeonGroupID)
  if not self.bIsTabLoadedFinish then
    self.InitTabID = InTabID
    self.InitDungeonGroupID = DungeonGroupID
    return
  end
  if InTabID ~= self.DungeonSystem:GetCurDungeonTabID() then
    self.DungeonSystem:SelectTabByID(self.TabIDList[InTabID])
  end
  local IsTop = self.TabInfoMap[InTabID].IsTop
  if not IsTop then
    self.CurDungeonType = self.DungeonSystem:GetCurDungeonType()
    self.CurDungeonGroupIDList = self.DungeonSystem:GetCurDungeonGroupIDList()
    self.CurDungeonTypeUIStyle = self.DungeonSystem:GetCurDungeonTypeUIStyle()
  end
  local TabIndex = self:GetTabIndexByTabID(InTabID)
  local PrevSelectedIndex = self.CurSelectTabIndex
  local PrevTabID = self.TabIDList[PrevSelectedIndex]
  local NotPlayAnimation = PrevSelectedIndex < 0
  self.CurSelectTabIndex = TabIndex
  if self.bIsTabLoadedFinish and self.TabWidget then
    local PrevWidget = self.TabWidget:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
    IsTop = self.TabInfoMap[PrevTabID] and self.TabInfoMap[PrevTabID].IsTop
    self:SetTabSelectedUI(PrevWidget, false, IsTop)
    local CurWidget = self.TabWidget:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
    IsTop = self.TabInfoMap[InTabID].IsTop
    self:SetTabSelectedUI(CurWidget, true, IsTop, NotPlayAnimation)
    self.TabWidget:BP_SetSelectedItem(self.CurSelectTabIndex - 1)
  end
  if DungeonGroupID then
    for index, TempDungeonGroupID in pairs(self.CurDungeonGroupIDList) do
      if TempDungeonGroupID == DungeonGroupID then
        self.ScrollWidgetIndex = index - 1
        break
      end
    end
  end
  self:_RefreshMultipleRewardPanel(InTabID)
  if IsTop then
    self.WidgetBP.Overlay_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Dungeon:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:UpdateGuideBookMaterialSwitchState()
    self:RefreshCustomViewMission()
    return
  end
  if self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard then
    self.WidgetBP.Overlay_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Overlay_Dungeon:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week then
    self.WidgetBP.Overlay_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Dungeon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.WorldBoss then
    self.WidgetBP.Overlay_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Dungeon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:RefreshUniFallViewData()
  if self.RedDotUIModule and PrevSelectedIndex and PrevSelectedIndex > 0 then
    local PrevTabID = self.TabIDList[PrevSelectedIndex]
    if PrevTabID then
      local IsTop = self.TabInfoMap[PrevTabID].IsTop
      if not IsTop then
        local DungeonGroupIDList = self.DungeonSystem:GetDungeonGroupIDListByTabID(PrevTabID)
        if DungeonGroupIDList and next(DungeonGroupIDList) then
          self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, DungeonGroupIDList)
        end
      end
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:GetTabIndexByTabID(InTabID)
  for index, TabID in pairs(self.TabIDList) do
    if TabID == InTabID then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:ClearEntryController()
  for _, EntryController in pairs(self.EntryControllerList) do
    EntryController:OnDestruct()
  end
  self.EntryControllerList = {}
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:RefreshCustomViewMission()
  self.WidgetBP.Text_Deatil:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900149))
  self.WidgetBP.CustomView_Mission:ClearItems()
  self.WidgetBP.CustomView_Mission:BP_ScrollItemIntoTop(0)
  local CharacterID = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetGuideBookGuidingCharacterID()
  local CharacterGuideBook = {}
  if not CharacterID or 0 == CharacterID then
    self.WidgetBP.Panel_Mission:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.PanelNone:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Panel_Mission:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.PanelNone:SetVisibility(UE.ESlateVisibility.Collapsed)
    local IsMaxWorldLv = not self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
    CharacterGuideBook = self.PlayerDetailDataModule:GetCharacterGuideBookMaterialSource(CharacterID, true, IsMaxWorldLv)
  end
  local EntryList = {}
  self.CharacterGuideBook = {}
  for index, info in pairs(CharacterGuideBook) do
    EntryList[#EntryList + 1] = 0
    local Title = self.ParentSubModule.SubModuleConfig.CharacterGuideBookMaterialGroupText[index]
    self.CharacterGuideBook[#self.CharacterGuideBook + 1] = {Name = Title}
    for _, v in pairs(info) do
      EntryList[#EntryList + 1] = 1
      self.CharacterGuideBook[#self.CharacterGuideBook + 1] = v
    end
  end
  if 0 == _SP.CountOfTableValue(CharacterGuideBook) then
    self.CharacterGuideBook.IsCompleted = true
    EntryList[#EntryList + 1] = 1
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  end
  self.WidgetBP.CustomView_Mission:SetEntryList(EntryList)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:RefreshUniFallViewData()
  self:ClearEntryController()
  local CurActiveUniFallView = self:GetCurActiveUniFallView()
  if not CurActiveUniFallView then
    return
  end
  local EntryControllerClassPath = self.ParentSubModule.SubModuleConfig.EntryControllerLuaPath.Material
  if CurActiveUniFallView == self.WidgetBP.UniFallView_Dungeon then
    EntryControllerClassPath = self.ParentSubModule.SubModuleConfig.EntryControllerLuaPath.Monster
  end
  for _, DungeonGroupID in pairs(self.CurDungeonGroupIDList) do
    local EntryController = _SP.MakeClass(EntryControllerClassPath).New(self, DungeonGroupID)
    self.EntryControllerList[#self.EntryControllerList + 1] = EntryController
  end
  CurActiveUniFallView:BP_ResetItems(#self.EntryControllerList)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnEntryInitialized_Tab(DelegateID, index, Widget)
  self.WidgetHandleMap[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnButtonClicked_Tab, index)
  local TabID = self.TabIDList[index + 1]
  local TabConfig = self.TabInfoMap[TabID].DungeonTabConfig
  local IsTop = self.TabInfoMap[TabID].IsTop
  Widget.Text_NameSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  Widget.Text_NameNoSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  local TabDesc = _SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabDesc)
  if IsTop then
    local CharacterID = self.PlayerDetailDataModule:GetGuideBookGuidingCharacterID()
    local headIconPath
    TabDesc = ""
    if CharacterID and CharacterID > 0 then
      local CharacterName = self.PlayerDetailDataModule:GetCharacterName(CharacterID)
      local CharacterConfig = self.PlayerDetailDataModule:GetCharacterClientConfig(CharacterID)
      if CharacterConfig then
        local CharacterNameID = CharacterConfig.Name
        local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(nil, CharacterNameID)
        if bHasTranslated then
          CharacterName = TransContent
        end
      end
      TabDesc = CharacterName
      local InstID = self.PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID)
      headIconPath = self.PlayerDetailDataModule:GetCharacterCardIcon(InstID)
      if not headIconPath then
        local CharacterData = self.PlayerDetailDataModule:GetCharacterDataByTID(CharacterID, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
        if CharacterData then
          headIconPath = CharacterData:GetCardIcon()
        end
      end
    end
    if not headIconPath then
      Widget.Img_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.Img_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadIcon, Widget, "Img_Head")
    end
  end
  if not TabDesc or "" == TabDesc then
    Widget.Text_DetailSel:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_DetailNoSel:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Text_DetailSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_DetailNoSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_DetailSel:SetText(TabDesc)
    Widget.Text_DetailNoSel:SetText(TabDesc)
  end
  local NotPlayAnimation = self.CurSelectTabIndex < 0
  if self.CurSelectTabIndex and index + 1 == self.CurSelectTabIndex then
    self:SetTabSelectedUI(Widget, true, IsTop, NotPlayAnimation)
  else
    self:SetTabSelectedUI(Widget, false, IsTop, NotPlayAnimation)
  end
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(DUNGEONTAB_REDDOT_TYPE, Widget.UMG_Common_RedDot, TabID)
    self.RedDotHandleList[index] = RedDotHandle
    self:_DisplayTabDoubleRewardTagView(Widget, TabID)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:_DisplayTabDoubleRewardTagView(TabItemWidget, TabID)
  local CornerTagview = TabItemWidget and TabItemWidget.UMG_CornerTag_Common
  if CornerTagview then
    CornerTagview:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not self.RedDotUIModule:IsRedDotActive(DUNGEONTAB_REDDOT_TYPE, TabID) and self.DungeonSystem and self.DungeonSystem:GetMultiRewardActivityDataByTabID(TabID) ~= nil then
      CornerTagview:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if not (CornerTagview.ImgBgColor and CornerTagview.TextColor and CornerTagview.Img_Bg) or not CornerTagview.Text_CornerTag then
        return
      else
        local ImgBgColorTable = CornerTagview.ImgBgColor:ToTable()
        local TextColorTable = CornerTagview.TextColor:ToTable()
        local ItemBgColor = ImgBgColorTable[9]
        local TextColor = TextColorTable[9]
        if ItemBgColor then
          CornerTagview.Img_Bg:SetColorAndOpacity(ItemBgColor)
        end
        if TextColor then
          CornerTagview.Text_CornerTag:SetColorAndOpacity(TextColor)
        end
        CornerTagview.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1030000107))
      end
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnTabRedDotActiveChange(RedDotConfigId, DynamicId, bActive)
  if not self.DungeonSystem then
    _SP.Logger.Log("c_UMG_DetectiveGuideUI_DungeonPanel_V2 :OnTabRedDotActiveChange DungeonSystem id nil")
    return
  end
  _SP.Logger.Log("c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnTabRedDotActiveChange  ", tostring(RedDotConfigId), "    ", tostring(DynamicId), "    ", tostring(bActive))
  if RedDotConfigId ~= DUNGEONTAB_REDDOT_TYPE and RedDotConfigId ~= REDDOT_CLIENT_CONFIG_TYPE.RepeatedDungeon_DungeonGroupID_Unlock then
    return
  end
  if RedDotConfigId == REDDOT_CLIENT_CONFIG_TYPE.RepeatedDungeon_DungeonGroupID_Unlock then
    local TabID = self.DungeonSystem:GetTabIDByDungeonGroupID(DynamicId)
    self:OnUpdateTabDoubleRewardTagView(TabID)
  elseif RedDotConfigId == DUNGEONTAB_REDDOT_TYPE then
    self:OnUpdateTabDoubleRewardTagView(DynamicId)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnUpdateTabDoubleRewardTagView(TabID)
  if self.TabWidget and nil ~= TabID then
    local TabIndex
    for i = 1, #(self.TabIDList or {}) do
      if TabID == self.TabIDList[i] then
        TabIndex = i
        break
      end
    end
    if TabIndex then
      local CurWidget = self.TabWidget:GetEntryWidgetFromItem(TabIndex - 1)
      if CurWidget then
        self:_DisplayTabDoubleRewardTagView(CurWidget, TabID)
      end
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnEntryReleased_Tab(DelegateID, Index)
  if self.WidgetHandleMap[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WidgetHandleMap[Index])
    self.WidgetHandleMap[Index] = nil
  end
  local RedDotHandle = self.RedDotHandleList[Index]
  if self.RedDotUIModule and RedDotHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    self.RedDotHandleList[Index] = nil
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:SetTabSelectedUI(Widget, bIsSelected, IsTop, NotPlayAnimation)
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if NotPlayAnimation then
    return
  end
  if not IsTop then
    Widget:WBPSetSelect(bIsSelected)
    return
  end
  if bIsSelected then
    Widget:StopAnimation(Widget.Select_Out)
    Widget:PlayAnimation(Widget.Select_In)
  else
    Widget:StopAnimation(Widget.Select_In)
    Widget:PlayAnimation(Widget.Select_Out)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnEntryInitialized(DelegateID, index, Widget)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP(Widget)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnEntryReleased(DelegateID, index)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP()
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnTabInitFinished(DelegateID)
  self.bIsTabLoadedFinish = true
  if self.InitTabID then
    self:OnDungeonTabSelected(self.InitTabID, self.InitDungeonGroupID)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnListInitFinished(DelegateID)
  if self.ScrollWidgetIndex then
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoView(self.ScrollWidgetIndex)
    self.ScrollWidgetIndex = nil
  else
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoTop(0)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnButtonClicked_Tab(DelegateID, Index)
  if Index + 1 ~= self.CurSelectTabIndex then
    self.DungeonSystem:SelectTabByID(self.TabIDList[Index + 1])
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OpenRewardItemTip(DungeonGroupID, RewardIndex)
  if not DungeonGroupID then
    return
  end
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New : PopupSystem is nil")
    return
  end
  local RewardIDList = self.DungeonSystem:GetRewardIDListByDungeonGroupID(DungeonGroupID)
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndex or 1
  }
  self.PopupSystem:OnShowPropsTips(args, "DetectGuide_Dungeon")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:GetLimitChangeCount(LimitType, CurChallengeCount, MaxChallengeCount)
  local TextLimitCountTransID = 1010600020
  if LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
    TextLimitCountTransID = 1010600021
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(TextLimitCountTransID)
  local Text = string.format("%s %d/%d", DescText, CurChallengeCount, MaxChallengeCount)
  return Text
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:GetCurActiveUniFallView()
  if self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard then
    return self.WidgetBP.UniFallView_Level
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week or self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.WorldBoss then
    return self.WidgetBP.UniFallView_Dungeon
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnStaminaChange(CurStamina)
  for _, EntryController in pairs(self.EntryControllerList) do
    if EntryController.UpdateCostText then
      EntryController:UpdateCostText(CurStamina)
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnMissionCustomViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if not self.CharacterGuideBook then
    return
  end
  if self.CharacterGuideBook.IsCompleted then
    Widget.Panel_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Over:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_Over:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900168))
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
    self.WidgetBP.CustomView_Mission:BP_SetSelectedItem(0)
    return
  end
  local GuideBookData = self.CharacterGuideBook[ItemIndex]
  if GuideBookData.Name and Widget.Text_Title then
    _SP.UIManager:SetNavigationContextId(Widget, 1)
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GuideBookData.Name))
    return
  end
  local IsWeekLimit = GuideBookData.IsWeekLimit
  Widget.Panel_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local DescTrans = _SP.MultiLanguageManager:GetLanguageTransData(GuideBookData.TitleTransID)
  Widget.RichText_Name:SetText("<u>" .. DescTrans .. "</>")
  Widget.Panel_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
  if nil == IsWeekLimit then
    Widget.Panel_WeeklyNoNum:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Weekly:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local LimitType = _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week
    if false == IsWeekLimit then
      LimitType = _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day
    end
    local PassRemainCount = GuideBookData.PassRemainCount or 0
    local LimitParam = GuideBookData.LimitParam or 0
    local Text = self:GetLimitChangeCount(LimitType, PassRemainCount, LimitParam)
    if PassRemainCount > 0 then
      Widget.Panel_Weekly:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Panel_WeeklyNoNum:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_WeeklyTips:SetText(Text)
    else
      Widget.Panel_Weekly:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Panel_WeeklyNoNum:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Text_WeeklyTipsNoNum:SetText(Text)
    end
  end
  if GuideBookData.StaminaCost then
    Widget.UMG_DetectiveGuideUI_Common_Power:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if _SP.NetWork:GetStaminaCur() >= GuideBookData.StaminaCost then
      Widget.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText(GuideBookData.StaminaCost)
    else
      Widget.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText("<_N_Warn34>" .. tostring(GuideBookData.StaminaCost) .. "</>")
    end
  else
    Widget.UMG_DetectiveGuideUI_Common_Power:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000108))
  local RewardCount = GuideBookData.ItemList and #GuideBookData.ItemList or 0
  Widget.UniFallView_Item:BP_SetListItems(RewardCount)
  local UniFallViewWidget = Widget.UniFallView_Item
  self:InitAwardItemListHandle(ItemIndex, UniFallViewWidget, GuideBookData.ItemList)
  if self.BtnGoHandleList[GuideBookData.SourceID] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnGoHandleList[GuideBookData.SourceID])
  end
  self.BtnGoHandleList[GuideBookData.SourceID] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Go.OnClicked, self, self.OnButtonClicked_Btn_Enter, GuideBookData.SourceID)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:InitAwardItemListHandle(ItemIndex, Widget, RewardData)
  self.bindItem_RewardList[ItemIndex] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryInitialized, self, self.OnAwardItemListInitialized, ItemIndex, RewardData)
  self.bindItem_RewardListReleaseHandle[ItemIndex] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryReleased, self, self.OnAwardItemListReleased, ItemIndex)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:UnInitAwardItemListHandle()
  for key, value in pairs(self.bindItem_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(value)
  end
  self.bindItem_RewardList = {}
  for key, value in pairs(self.bindItem_RewardListReleaseHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(value)
  end
  self.bindItem_RewardListReleaseHandle = {}
  if _SP.SPUtil.CountTableNum(self.ItemAwardClick) > 0 then
    for key, Itemvalue in pairs(self.ItemAwardClick) do
      if _SP.SPUtil.CountTableNum(Itemvalue) > 0 then
        for key, value in pairs(Itemvalue) do
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
        end
      end
    end
  end
  self.ItemAwardClick = {}
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnAwardItemListInitialized(DelegateID, Index, Widget, ItemIndex, RewardData)
  Index = Index + 1
  if not RewardData or not RewardData[Index] then
    return
  end
  local RewardId = RewardData[Index].ItemID
  local Count = RewardData[Index].Count
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardId, Count, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false, false)
  if not self.ItemAwardClick[ItemIndex] then
    self.ItemAwardClick[ItemIndex] = {}
  end
  local RewardIDList = {}
  for i, Info in pairs(RewardData) do
    RewardIDList[i] = Info.ItemID
  end
  self.ItemAwardClick[ItemIndex][Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClick_ItemRewards, Index, RewardIDList)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnAwardItemListReleased(DelegateID, Index, Widget, ItemIndex)
  local ParentEvents = self.ItemAwardClick[ItemIndex]
  if ParentEvents then
    local AwardItemListBindEvent = ParentEvents[Index + 1]
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListBindEvent)
    self.ItemAwardClick[ItemIndex][Index + 1] = nil
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnMissionCustomViewReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.bindItem_RewardList[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem_RewardList[ItemIndex])
    self.bindItem_RewardList[ItemIndex] = nil
  end
  if self.bindItem_RewardListReleaseHandle[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem_RewardListReleaseHandle[ItemIndex])
    self.bindItem_RewardListReleaseHandle[ItemIndex] = nil
  end
  if _SP.SPUtil.CountTableNum(self.ItemAwardClick[ItemIndex]) > 0 then
    for key, value in pairs(self.ItemAwardClick[ItemIndex]) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
    self.ItemAwardClick[ItemIndex] = {}
  end
  local GuideBookData = self.CharacterGuideBook[ItemIndex]
  if not GuideBookData then
    return
  end
  if self.BtnGoHandleList[GuideBookData.SourceID] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnGoHandleList[GuideBookData.SourceID])
    self.BtnGoHandleList[GuideBookData.SourceID] = nil
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:BindEvent_UMG_DetectiveGuideUI_CharacterGuideBook_SwitchBtn_Btn_Switch_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("CharacterGuideBook", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterGuideBook")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:BindEvent_Btn_None_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("CharacterGuideBook", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterGuideBook")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnClick_ItemRewards(delegateID, RewardIndexN, RewardIDList)
  if not self.PopupSystem then
    return
  end
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndexN or 1
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnButtonClicked_Btn_Enter(DelegateID, SourceID)
  local IsReachable = self.PlayerDetailDataModule:IsGuideBookMaterialSourceReachable(SourceID)
  if not IsReachable.IsUnlock then
    local LockReason = 1010700122
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and LockReason > 0 then
      PopupModule:ShowToastWidgetByID(LockReason)
    end
    return
  end
  self.PlayerDetailDataModule:GotoGuideBookMaterialSource(SourceID)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:BindEvent_UMG_Common_Btn_Switch_ButtonClickedEvent()
  local MaterialSwitchState = self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
  self.PlayerDetailDataModule:Request_ChangeGuideBookMaterialSwitchState(not MaterialSwitchState)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:UpdateGuideBookMaterialSwitchState(state, old_state, bIsActive)
  local MaterialSwitchState = self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
  self.WidgetBP.UMG_Common_Btn_Switch:NativeSetPlayAnimation(bIsActive or false)
  self.WidgetBP.UMG_Common_Btn_Switch:WBPSetActive(MaterialSwitchState)
  if nil ~= state then
    self:RefreshCustomViewMission()
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:_RefreshMultipleRewardPanel(TabId)
  if self.WidgetBP.Umg_MultipleReward then
    self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local TabID = self.TabIDList[self.CurSelectTabIndex]
  if TabID then
    local IsTop = self.TabInfoMap[TabID].IsTop
    if IsTop then
      return
    end
  end
  if self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard and self.WidgetBP.Umg_MultipleReward and self.DungeonSystem and self.DungeonSystem.GetMultiRewardActivityDataByTabID then
    local Data = self.DungeonSystem:GetMultiRewardActivityDataByTabID(TabId)
    if Data then
      self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local CountType = Data.CountType
      local RemainCount = Data.bCountReady == true and Data.RemainCount or 0
      local MaxCount = Data.Count
      self.WidgetBP.Umg_MultipleReward.Text_Limited:SetText(_SP.FormatMultiRewardActivityTips(CountType, RemainCount, MaxCount))
      _SP.Logger.Log("c_UMG_DetectiveGuideUI_DungeonPanel_V2:_RefreshMultipleRewardPanel : TabId  ", tostring(TabId))
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_V2:OnKeyHappened_UIManager(bPressed, UIInputEvent)
  if bPressed then
    if not self.TabIDList then
      return
    end
    local TabID = self.TabIDList[self.CurSelectTabIndex]
    if TabID then
      local IsTop = self.TabInfoMap[TabID].IsTop
      if IsTop then
        if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
          _SP.AudioUtil.PlayAudioAt2DSync(14005)
          self:BindEvent_UMG_Common_Btn_Switch_ButtonClickedEvent()
          return true
        elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
          _SP.AudioUtil.PlayAudioAt2DSync(14005)
          _SP.SystemFunctionController:SwitchMutexGroup("CharacterGuideBook", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterGuideBook")
          return true
        end
      end
    end
  end
  return false
end

return c_UMG_DetectiveGuideUI_DungeonPanel_V2
