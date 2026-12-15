local c_UMG_DetectiveGuideUI_DungeonPanel_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Material_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Time_Material_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Time_Monster_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Txt_Time_Text = ""
  self.WidgetBinding.Switcher_Content_ActiveWidgetIndex = 0
  self.WidgetBinding.Txt_Time_Material_Text = ""
  self.WidgetBinding.Panel_Time_Material_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_Time_Monster_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetHandleMap = {}
  self.EntryControllerList = {}
  self.WidgetBPHandleList = {}
  self.ImageHandleList = {}
  self.RedDotHandleList = {}
  self.bIsTabLoadedFinish = false
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self.OnEntryInitialized_Tab)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Material.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Monster.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryReleased, self, self.OnEntryReleased_Tab)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Material.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Monster.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Tab.BP_OnListInitFinished, self, self.OnTabInitFinished)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Material.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Monster.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.DungeonSystem = self:GetSubModuleSystem("DetectiveGuideDungeon")
  self.DungeonSystem.Delegate_InitDataFinish:Bind(self, self.OnInitDataFinish)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.OnStaminaChangeHandle = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnStaminaChange)
  self.CurSelectTabIndex = -1
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnUnInitialize()
  if self.OnStaminaChangeHandle then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaChangeHandle)
    self.OnStaminaChangeHandle = nil
  end
  for index, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self.DungeonSystem.Delegate_InitDataFinish:UnBind()
  self:ClearEntryController()
  if self.RedDotUIModule then
    if self.CurSelectTabIndex and self.CurSelectTabIndex > 0 then
      local TabID = self.TabIDList[self.CurSelectTabIndex]
      if TabID then
        local DungeonGroupIDList = self.DungeonSystem:GetDungeonGroupIDListByTabID(TabID)
        if DungeonGroupIDList and next(DungeonGroupIDList) then
          self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, DungeonGroupIDList)
        end
      end
    end
    for _, RedDotHandle in pairs(self.RedDotHandleList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
    self.RedDotHandleList = {}
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnShow()
  self.bIsTabLoadedFinish = false
  self.WidgetBP.List_Tab:BP_ResetItems(#self.TabIDList)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnHidden()
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnInitDataFinish()
  self.TabIDList = self.DungeonSystem:GetDungeonTabIDList()
  self.TabInfoMap = self.DungeonSystem:GetDungeonTabInfoMap()
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnDungeonTabSelected(InTabID, DungeonGroupID)
  self.CurDungeonType = self.DungeonSystem:GetCurDungeonType()
  self.CurDungeonGroupIDList = self.DungeonSystem:GetCurDungeonGroupIDList()
  self.CurDungeonTypeUIStyle = self.DungeonSystem:GetCurDungeonTypeUIStyle()
  local TabIndex = self:GetTabIndexByTabID(InTabID)
  local PrevSelectedIndex = self.CurSelectTabIndex
  self.CurSelectTabIndex = TabIndex
  if self.bIsTabLoadedFinish then
    local PrevWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
    self:SetTabSelectedUI(PrevWidget, false, true)
    local CurWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
    self:SetTabSelectedUI(CurWidget, true, true)
    self.WidgetBP.List_Tab:BP_SetSelectedItem(self.CurSelectTabIndex - 1)
  end
  if DungeonGroupID then
    for index, TempDungeonGroupID in pairs(self.CurDungeonGroupIDList) do
      if TempDungeonGroupID == DungeonGroupID then
        self.ScrollWidgetIndex = index - 1
        break
      end
    end
  end
  if self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard then
    self.WidgetBinding.Switcher_Content_ActiveWidgetIndex = 0
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week then
    self.WidgetBinding.Switcher_Content_ActiveWidgetIndex = 1
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.WorldBoss then
    self.WidgetBinding.Switcher_Content_ActiveWidgetIndex = 1
  end
  self:UpdateLimitChangeCount()
  self:RefreshUniFallViewData()
  if self.RedDotUIModule and PrevSelectedIndex and PrevSelectedIndex > 0 then
    local PrevTabID = self.TabIDList[PrevSelectedIndex]
    if PrevTabID then
      local DungeonGroupIDList = self.DungeonSystem:GetDungeonGroupIDListByTabID(PrevTabID)
      if DungeonGroupIDList and next(DungeonGroupIDList) then
        self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, DungeonGroupIDList)
      end
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:GetTabIndexByTabID(InTabID)
  for index, TabID in pairs(self.TabIDList) do
    if TabID == InTabID then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:ClearEntryController()
  for _, EntryController in pairs(self.EntryControllerList) do
    EntryController:OnDestruct()
  end
  self.EntryControllerList = {}
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:RefreshUniFallViewData()
  self:ClearEntryController()
  local CurActiveUniFallView = self:GetCurActiveUniFallView()
  if not CurActiveUniFallView then
    return
  end
  local EntryControllerClassPath = self.ParentSubModule.SubModuleConfig.EntryControllerLuaPath.Material
  if CurActiveUniFallView == self.WidgetBP.List_Monster then
    EntryControllerClassPath = self.ParentSubModule.SubModuleConfig.EntryControllerLuaPath.Monster
  end
  for _, DungeonGroupID in pairs(self.CurDungeonGroupIDList) do
    local EntryController = _SP.MakeClass(EntryControllerClassPath).New(self, DungeonGroupID)
    self.EntryControllerList[#self.EntryControllerList + 1] = EntryController
  end
  CurActiveUniFallView:BP_ResetItems(#self.EntryControllerList)
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnEntryInitialized_Tab(DelegateID, index, Widget)
  self.WidgetHandleMap[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Tab.OnClicked, self, self.OnButtonClicked_Tab, index)
  local TabID = self.TabIDList[index + 1]
  local TabConfig = self.TabInfoMap[TabID].DungeonTabConfig
  self.DungeonSystem:LoadIcon(TabConfig.TabIcon, self, self.OnTadIconLoadedFinish, index)
  Widget.Txt_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  Widget.Txt_Desc:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabDesc))
  if self.CurSelectTabIndex and index + 1 == self.CurSelectTabIndex then
    self:SetTabSelectedUI(Widget, true)
  else
    self:SetTabSelectedUI(Widget, false)
  end
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonTab, Widget.UMG_Common_RedDot, TabID)
    self.RedDotHandleList[index] = RedDotHandle
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnEntryReleased_Tab(DelegateID, Index)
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

function c_UMG_DetectiveGuideUI_DungeonPanel_New:SetTabSelectedUI(Widget, bIsSelected, bPlayAnimation)
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:StopAnimation(Widget.Select_Out)
    Widget:PlayAnimation(Widget.Select_In)
    if Widget.SelectIcon then
      local Color = Widget.SelectIcon:Get(2):ToLinearColor()
      Widget.Img_Icon:SetColorAndOpacity(Color)
    end
  else
    if Widget.SelectIcon then
      local Color = Widget.SelectIcon:Get(1):ToLinearColor()
      Widget.Img_Icon:SetColorAndOpacity(Color)
    end
    if bPlayAnimation then
      Widget:StopAnimation(Widget.Select_In)
      Widget:PlayAnimation(Widget.Select_Out)
    else
      Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnTadIconLoadedFinish(Texture, Index)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index)
  if Widget then
    Widget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnEntryInitialized(DelegateID, index, Widget)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP(Widget)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnEntryReleased(DelegateID, index)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP()
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnTabInitFinished(DelegateID)
  self.bIsTabLoadedFinish = true
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnListInitFinished(DelegateID)
  if self.ScrollWidgetIndex then
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoView(self.ScrollWidgetIndex)
    self.ScrollWidgetIndex = nil
  else
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoTop(0)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnButtonClicked_Tab(DelegateID, Index)
  if Index + 1 ~= self.CurSelectTabIndex then
    self.DungeonSystem:SelectTabByID(self.TabIDList[Index + 1])
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OpenRewardItemTip(DungeonGroupID, RewardIndex)
  if not DungeonGroupID then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New : PopupSystem is nil")
    return
  end
  local RewardIDList = self.DungeonSystem:GetRewardIDListByDungeonGroupID(DungeonGroupID)
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndex or 1
  }
  PopupSystem:OnShowPropsTips(args, "DetectGuide_Dungeon")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:UpdateLimitChangeCount()
  local CurDungeonTypeConfig = self.DungeonSystem:GetCurDungeonTypeConfig()
  if not CurDungeonTypeConfig then
    return
  end
  local LimitType = CurDungeonTypeConfig.LimitType
  if LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.None then
    self.WidgetBinding.Txt_Time_Text = ""
    self.WidgetBinding.Txt_Time_Material_Text = ""
    self.WidgetBinding.Panel_Time_Material_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Panel_Time_Monster_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.Panel_Time_Material_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Panel_Time_Monster_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local CurChallengeCount = self.DungeonSystem:GetCurChallengeCount() or 0
  local MaxChallengeCount = CurDungeonTypeConfig.LimitParam or 0
  local TextLimitCountTransID = 1010600020
  if LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
    TextLimitCountTransID = 1010600021
  elseif LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week then
    TextLimitCountTransID = 1010600020
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(TextLimitCountTransID)
  if 0 == CurChallengeCount then
    self.WidgetBinding.Txt_Time_Text = string.format("%s <_H_Warn34>%d</>/%d", DescText, CurChallengeCount, MaxChallengeCount)
    self.WidgetBinding.Txt_Time_Material_Text = string.format("%s <_H_Warn34>%d</>/%d", DescText, CurChallengeCount, MaxChallengeCount)
  else
    self.WidgetBinding.Txt_Time_Text = string.format("%s %d/%d", DescText, CurChallengeCount, MaxChallengeCount)
    self.WidgetBinding.Txt_Time_Material_Text = string.format("%s %d/%d", DescText, CurChallengeCount, MaxChallengeCount)
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:GetCurActiveUniFallView()
  if self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard then
    return self.WidgetBP.List_Material
  elseif self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week or self.CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.WorldBoss then
    return self.WidgetBP.List_Monster
  end
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New:OnStaminaChange(CurStamina)
  for _, EntryController in pairs(self.EntryControllerList) do
    if EntryController.UpdateCostText then
      EntryController:UpdateCostText(CurStamina)
    end
  end
end

return c_UMG_DetectiveGuideUI_DungeonPanel_New
