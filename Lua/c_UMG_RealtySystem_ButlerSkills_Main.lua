local c_UMG_RealtySystem_ButlerSkills_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SkillState = {
  Deactive = 1,
  Active = 2,
  Lock = 3,
  Unlock = 4
}
local SkillStateIconWidget = {
  [SkillState.Deactive] = "Img_Icon_NotActivated",
  [SkillState.Active] = "Img_Icon_Activated",
  [SkillState.Lock] = "Img_Icon_Lock",
  [SkillState.Unlock] = "Img_Icon_UnLock"
}

local function SetWidgetShow(Widget, bShow)
  if Widget and Widget.SetVisibility then
    Widget:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButlerSkills_Progress_Info_Text_Progess_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButlerSkills_Progress_Info_Text_Tag_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CommonTop = self.ViewModel:GetWidgetLuaObject("UMG_Common_Top")
  self.TopInfo = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  self.SkillInfoController = self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_ButlerSkills_Info_Panle")
  self.SysHBSUI = self:GetSubModuleSystem("SysButlerSkillUI")
  self.SMHB = self:GetOtherSubModule("HomesteadButler")
  self.SysHBData = self.SMHB and self.SMHB:GetSubModuleSystem("HomesteadButler")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  if self.SysHBData then
    self.SkillUpdateHandle = self.SysHBData:RegisterOnHouseButlerSkillUpdateDelegate(self, self.OnSkillUpdate)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("ButlerSkills_Progress_Info_Text_Tag_Text", 1925100269)
  self.ListBindHandle = {}
  self.ListBindHandle[1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Skill.BP_OnEntryInitialized, self, self.OnSkillItemInit)
  self.ListBindHandle[2] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Skill.BP_OnEntryReleased, self, self.OnSkillItemRelease)
  self.BindSkillClick = {}
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnUnInitialize()
  for _, Handle in pairs(self.ListBindHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.ListBindHandle = nil
  for _, Handle in pairs(self.BindSkillClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.BindSkillClick = nil
  if self.SkillUpdateHandle then
    if self.SysHBData then
      self.SysHBData:UnRegisterOnHouseButlerSkillUpdateDelegate(self.SkillUpdateHandle)
    end
    self.SkillUpdateHandle = nil
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnShow()
  if not (self.SysHBSUI and self.SMHB) or not self.SysHBData then
    return
  end
  self.CurHouseId = self.SysHBSUI.HouseID or self.SysHBData:GetCurrentHouseId()
  if self.CommonTop then
    local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, self.CurHouseId)
    local HouseName = HouseData and HouseData.BusinessName
    self.CommonTop:SetCommonTitle(nil, HouseName, 1925100006)
    self.CommonTop:BindCloseBtnClick(self, self.TryExit)
  end
  if self.TopInfo then
    self.TopInfo:SetFeatureKey(nil)
    self.TopInfo:SetNavigationContextId(4)
    self:SetCurrencyInfo(21100008, true)
  end
  local SMHouse = self:GetOtherSubModule("House")
  self.IsOwnedHouse = nil == SMHouse or SMHouse:IsOwnedHouse(self.CurHouseId)
  self.SkillGroupList = self.SMHB:GetButlerSkillGroupIDListByHouseID(self.CurHouseId)
  local ButlerId = self.SMHB:GetHouseButlerCharacterUIDByHouseID(self.CurHouseId)
  self.HasButler = ButlerId and ButlerId > 0
  self:ShowSkill()
  self.SysHBSUI.HouseID = nil
  self.SysHBSUI.DefaultSelectSkillGroup = nil
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnHidden()
end

function c_UMG_RealtySystem_ButlerSkills_Main:ShowSkill()
  self.SkillItemDataList = {}
  self.CurSelectIdx = self.CurSelectIdx or 1
  local UnlockSkillNum = 0
  for _, SkillGroup in pairs(self.SkillGroupList) do
    local SkillData = self.SMHB:GetHouseSkillDataBySkillGroup(self.CurHouseId, SkillGroup)
    if SkillData then
      local DisplayConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseInteriorButlerSkillTable, SkillGroup)
      local CanUpgrade, State = self:GetSkillState(SkillData)
      local CostEnough = self.SMHB:CheckSkillGroupUngradeCostEnough(SkillGroup)
      self.SkillItemDataList[#self.SkillItemDataList + 1] = {
        SkillGroup = SkillGroup,
        SkillData = SkillData,
        DisplayConfig = DisplayConfig,
        CanUpgrade = CanUpgrade,
        State = State,
        CostEnough = CostEnough
      }
      if SkillData and SkillData.Level > 0 then
        UnlockSkillNum = UnlockSkillNum + 1
      end
      if SkillGroup == self.SysHBSUI.DefaultSelectSkillGroup then
        self.CurSelectIdx = #self.SkillItemDataList
      end
    end
  end
  self.CurSelectIdx = math.min(self.CurSelectIdx, #self.SkillItemDataList)
  self:SetWidgetLuaBindingValue("ButlerSkills_Progress_Info_Text_Progess_Text", string.format("<Highlight>%d</>/%d", UnlockSkillNum, #self.SkillItemDataList))
  self.WidgetBP.UniFallView_Skill:BP_ResetItems(#self.SkillItemDataList)
  self.WidgetBP.UniFallView_Skill:BP_SetSelectedItem(self.CurSelectIdx - 1)
  self.WidgetBP.UniFallView_Skill:PlayAnimationByOrder(0.02)
  self:ShowSkillInfo(self.SkillItemDataList[self.CurSelectIdx])
end

function c_UMG_RealtySystem_ButlerSkills_Main:GetSkillState(SkillData)
  local State = SkillState.Lock
  local CanUpgrade = self.SMHB:CanSkillGroupUpgrade(self.CurHouseId, SkillData.SkillGroup)
  if not self.IsOwnedHouse then
    return CanUpgrade, State
  end
  if 0 == SkillData.Level then
    if CanUpgrade then
      State = SkillState.Unlock
    end
  elseif self.HasButler then
    State = SkillState.Active
  else
    State = SkillState.Deactive
  end
  return CanUpgrade, State
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnSkillItemInit(DelegateId, Index, Widget)
  Index = Index + 1
  local Data = self.SkillItemDataList[Index]
  if self.BindSkillClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSkillClick[Index])
    self.BindSkillClick[Index] = nil
  end
  if not Widget or not Data then
    return
  end
  self.BindSkillClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSkill, Index, Widget)
  local SkillData = Data.SkillData
  local State = Data.State
  SetWidgetShow(Widget.NotActivated, State == SkillState.Deactive)
  SetWidgetShow(Widget.Activated, State == SkillState.Active)
  SetWidgetShow(Widget.Lock, State == SkillState.Lock)
  SetWidgetShow(Widget.UnLock, State == SkillState.Unlock)
  SetWidgetShow(Widget.Img_Icon_Activated_Glow, Data.CanUpgrade and Data.CostEnough)
  SetWidgetShow(Widget.VX_Light_Group, Data.CanUpgrade and Data.CostEnough)
  SetWidgetShow(Widget.Panel_SkillLevel, SkillData.Level > 0 and State ~= SkillState.Deactive and State ~= SkillState.Lock)
  local DisplayLevelCap = self.SysHBData:GetSkillGroupLevelCap(self.CurHouseId, SkillData.SkillGroup)
  local IsMaxLevel = SkillData.Level > 0 and DisplayLevelCap <= SkillData.Level
  local LevelStr = IsMaxLevel and "Max" or _SP.MultiLanguageManager:TryGetLocalizedText(1920100183, nil, SkillData.Level)
  Widget.Text_Level:SetText(LevelStr)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = Widget.TextColor[IsMaxLevel and 2 or 1]
  Widget.Text_Level:SetColorAndOpacity(SlateColor)
  local DisplayConf = Data.DisplayConfig
  if DisplayConf then
    Widget.Text_Skill:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DisplayConf.SkillName))
    self.IconLoader:LoadIcon(DisplayConf.SkillIcon, self, self.OnLoadIcon, Widget[SkillStateIconWidget[State]])
  end
  if self.CurSelectIdx == Index then
    Widget:PlayAnimation(Widget.Select_In)
    Widget.Text_Skill:SetColorAndOpacity(Widget.TextSkill_Color[2])
  else
    Widget:PlayAnimation(Widget.Select_Out)
    Widget.Text_Skill:SetColorAndOpacity(Widget.TextSkill_Color[1])
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnSkillItemRelease(DelegateId, Index, Widget)
  Index = Index + 1
  if self.BindSkillClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSkillClick[Index])
    self.BindSkillClick[Index] = nil
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnClickSkill(DelegateId, Index, Widget)
  if self.CurSelectIdx == Index then
    return
  end
  local Data = self.SkillItemDataList[Index]
  if not Data then
    return
  end
  Widget:StopAllAnimations()
  Widget:PlayAnimation(Widget.Select_In)
  Widget.Text_Skill:SetColorAndOpacity(Widget.TextSkill_Color[2])
  local LastWidget = self.WidgetBP.UniFallView_Skill:GetEntryWidgetFromItem(self.CurSelectIdx - 1)
  if LastWidget then
    LastWidget:StopAllAnimations()
    LastWidget:PlayAnimation(LastWidget.Select_Out)
    LastWidget.Text_Skill:SetColorAndOpacity(LastWidget.TextSkill_Color[1])
  end
  self.CurSelectIdx = Index
  self:ShowSkillInfo(Data)
  self.SysHBSUI.LastSelectSkillGroup = Data.SkillGroup
end

function c_UMG_RealtySystem_ButlerSkills_Main:ShowSkillInfo(Data)
  if not self.SkillInfoController then
    return
  end
  self.SkillInfoController:ShowSkillInfo(Data)
end

function c_UMG_RealtySystem_ButlerSkills_Main:TryExit()
  if self.SysHBSUI then
    self.SysHBSUI:TryExitSystem()
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:DoSkillUpgrade()
  if not self.SMHB or not self.SysHBData then
    return
  end
  local Data = self.SkillItemDataList[self.CurSelectIdx]
  if not Data then
    return
  end
  if not self.SMHB:CanSkillGroupUpgrade(self.CurHouseId, Data.SkillGroup) then
    return
  end
  self.SysHBData:RequestHouseButlerUpgradeSkill(Data.SkillGroup)
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnSkillUpdate(bSuccess, SkillGroupList)
  if not bSuccess then
    return
  end
  self:ShowSkill()
  SkillGroupList = type(SkillGroupList) == "table" and SkillGroupList or {SkillGroupList}
  local SelectSkillData = self.SkillItemDataList[self.CurSelectIdx]
  if not SelectSkillData or not SelectSkillData.SkillData then
    return
  end
  for _, SkillGroup in pairs(SkillGroupList) do
    if SkillGroup == SelectSkillData.SkillGroup then
      local SkillData = SelectSkillData.SkillData
      if SkillData and 0 ~= SkillData.Level then
        if 1 == SkillData.Level then
          self.SkillInfoController:OnSkillUnlock()
          break
        end
        self.SkillInfoController:OnSkillUpgrade()
      end
      break
    end
  end
end

function c_UMG_RealtySystem_ButlerSkills_Main:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_RealtySystem_ButlerSkills_Main:SetCurrencyInfo(ItemID, bInit)
  if self.CurCurrencyItem == ItemID and not bInit then
    return
  end
  if not self.TopInfo then
    return
  end
  local CurrencyInfoList = {
    {ItemID = ItemID, bShowAddButton = false}
  }
  self.TopInfo:SetCurrencyInfoList(CurrencyInfoList)
  self.CurCurrencyItem = ItemID
end

return c_UMG_RealtySystem_ButlerSkills_Main
