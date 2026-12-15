local cw_BattleTutorialInfo_LevelTutorialSlot = {}

function cw_BattleTutorialInfo_LevelTutorialSlot:OnConstruct(PrtCtrl)
  self.PrtCtrl = PrtCtrl
  self.ButtonBinds = {}
  self.DungeonID = nil
  self.Widget = nil
end

function cw_BattleTutorialInfo_LevelTutorialSlot:LoadWidget(Widget)
  self:UnLoadWidget()
  if nil == Widget then
    _SP.Logger.LogError("cw_BattleTutorialInfo_LevelTutorialSlot:LoadWidget Widget is nil")
    return
  end
  self.Widget = Widget
  if Widget.UniFallView_Item then
    self.RewardInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardInitialized)
    self.RewardReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnRewardReleased)
  else
    _SP.Logger.LogWarn("cw_BattleTutorialInfo_LevelTutorialSlot:LoadWidget UniFallView_Item is nil")
  end
  if Widget.Btn_Go then
    self.EnterButtonBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Go.OnClicked, self, self.OnClickedEnter)
  else
    _SP.Logger.LogWarn("cw_BattleTutorialInfo_LevelTutorialSlot:LoadWidget Btn_Go is nil")
  end
end

function cw_BattleTutorialInfo_LevelTutorialSlot:UnLoadWidget()
  if self.RewardInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardInitHandle)
    self.RewardInitHandle = nil
  end
  if self.RewardReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardReleaseHandle)
    self.RewardReleaseHandle = nil
  end
  if self.EnterButtonBindHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnterButtonBindHandle)
    self.EnterButtonBindHandle = nil
  end
  for Index, _ in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.ButtonBinds = {}
  self.Widget = nil
  self.DungeonID = nil
  self.CharacterID = nil
end

function cw_BattleTutorialInfo_LevelTutorialSlot:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function cw_BattleTutorialInfo_LevelTutorialSlot:GetWidget()
  return self.Widget
end

function cw_BattleTutorialInfo_LevelTutorialSlot:SetRoleName(ShowName)
  if not self.Widget or not self.Widget.Text_RoleName then
    _SP.Logger.LogWarn("cw_BattleTutorialInfo_LevelTutorialSlot:SetRoleName Text_RoleName is nil")
    return
  end
  self.Widget.Text_RoleName:SetText(ShowName)
end

function cw_BattleTutorialInfo_LevelTutorialSlot:SetDungeonID(DungeonID)
  self.DungeonID = DungeonID
  if self.DungeonID == nil then
    _SP.Logger.LogError("cw_BattleTutorialInfo_LevelTutorialSlot:SetDungeonID DungeonID is nil")
    return
  end
  if not (self.PrtCtrl and self.PrtCtrl.CharTutorialUIDataSystem) or not self.Widget then
    return
  end
  local CharacterID = self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterIDByDungeonID(DungeonID)
  if CharacterID then
    self.CharacterID = CharacterID
    local CharacterClientConfig = self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterClientConfigByCharacterID(CharacterID)
    if CharacterClientConfig then
      local ShowName = CharacterClientConfig.NameWithJob and _SP.MultiLanguageManager:GetLanguageTransData(CharacterClientConfig.NameWithJob) or ""
      if self.Widget.Text_RoleName then
        local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.Widget.Text_RoleName, CharacterClientConfig.NameWithJob)
        if bHasTranslated then
          ShowName = TransContent
        end
      end
      if self.PrtCtrl.PlayerDetailDataModule then
        local MainCharacterID = self.PrtCtrl.PlayerDetailDataModule:GetCurrentMainCharacterID()
        if CharacterID == MainCharacterID then
          local PlayerInfo = _SP.NetWork:GetPlayerInfo()
          if nil ~= PlayerInfo and nil ~= PlayerInfo.role_name then
            ShowName = UE.USPFunctionLibrary.FormatText_CPP(ShowName, PlayerInfo.role_name)
          end
        end
      end
      self:SetRoleName(ShowName)
    else
      _SP.Logger.LogWarn(string.format("cw_BattleTutorialInfo_LevelTutorialSlot:SetDungeonID CharacterClientTable is nil CharacterID=%s", tostring(CharacterID)))
    end
  else
    local DungeonName = self.PrtCtrl.CharTutorialUIDataSystem:GetRepeatableDungeonsClientTableDungeonName(DungeonID)
    if DungeonName then
      self:SetRoleName(_SP.MultiLanguageManager:GetLanguageTransData(DungeonName))
    else
      self:SetRoleName("")
      _SP.Logger.LogWarn(string.format("cw_BattleTutorialInfo_LevelTutorialSlot:SetDungeonID DungeonName is nil DungeonID=%s", tostring(DungeonID)))
    end
  end
  self.AwardInfoList = self.PrtCtrl.CharTutorialUIDataSystem:GetAwardInfoListByDungeonID(DungeonID)
  if self.Widget.UniFallView_Item then
    local Length = _SP.SPUtil.CountTableNum(self.AwardInfoList)
    self.Widget.UniFallView_Item:BP_SetListItems(Length)
  end
  if self.Widget.Text_Go then
    self.Widget.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600028))
  end
end

function cw_BattleTutorialInfo_LevelTutorialSlot:GetDungeonID()
  return self.DungeonID
end

function cw_BattleTutorialInfo_LevelTutorialSlot:OnRewardInitialized(DelegateID, Index, Widget)
  if not (Widget and self.AwardInfoList) or not self.PrtCtrl then
    return
  end
  local TableIndex = Index + 1
  local AwardInfo = self.AwardInfoList[TableIndex]
  if not AwardInfo then
    return
  end
  local IsFirstPass = self.PrtCtrl.CharTutorialSystem and self.PrtCtrl.CharTutorialSystem:IsDungeonFirstPass(self.DungeonID)
  local State = IsFirstPass and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.PrtCtrl.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, AwardInfo.ItemID, AwardInfo.Num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  if self.ButtonBinds[TableIndex] == nil and Widget.Btn_ClickArea then
    self.ButtonBinds[TableIndex] = {}
    self.ButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:AwardItem_ButtonClickedEvent(TableIndex)
    end)
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function cw_BattleTutorialInfo_LevelTutorialSlot:OnRewardReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function cw_BattleTutorialInfo_LevelTutorialSlot:AwardItem_ButtonClickedEvent(TableIndex)
  if not (self.PrtCtrl and self.PrtCtrl.PopupSystem) or not self.AwardInfoList then
    return
  end
  local RewardIdList = {}
  for _, AwardInfo in ipairs(self.AwardInfoList) do
    RewardIdList[#RewardIdList + 1] = AwardInfo.ItemID
  end
  self.PrtCtrl.PopupSystem:OnShowPropsTips({ItemListIds = RewardIdList, CurClickIndex = TableIndex})
end

function cw_BattleTutorialInfo_LevelTutorialSlot:OnClickedEnter()
  if not (self.PrtCtrl and self.PrtCtrl.PopupSystem) or not self.PrtCtrl.CharTutorialUIDataSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010610040)
  local CharacterClientConfig = self.CharacterID and self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterClientConfigByCharacterID(self.CharacterID)
  local ContentName
  if CharacterClientConfig and CharacterClientConfig.Name then
    ContentName = _SP.MultiLanguageManager:GetLanguageTransData(CharacterClientConfig.Name)
  else
    local DungeonName = self.PrtCtrl.CharTutorialUIDataSystem:GetRepeatableDungeonsClientTableDungeonName(self.DungeonID)
    if DungeonName then
      ContentName = _SP.MultiLanguageManager:GetLanguageTransData(DungeonName)
    end
  end
  if not ContentName then
    return
  end
  args.content = _SP.LocalizeUtil.FormatText(tips, ContentName)
  args.isNotShowClose = true
  
  function args.confirmCallBack()
    self.PrtCtrl:EnterCharTutorialByDungeonID(self.DungeonID)
  end
  
  function args.cancelCallBack()
  end
  
  self.PrtCtrl.PopupSystem:OnOpenDialog(args)
end

return cw_BattleTutorialInfo_LevelTutorialSlot
