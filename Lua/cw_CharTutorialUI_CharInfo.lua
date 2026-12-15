local cw_CharTutorialUI_CharInfo = {}

function cw_CharTutorialUI_CharInfo:OnConstruct(PrtCtrl)
  self.PrtCtrl = PrtCtrl
  self.ButtonBinds = {}
  self.DungeonID = nil
  self.Widget = nil
end

function cw_CharTutorialUI_CharInfo:LoadWidget(Widget)
  self:UnLoadWidget()
  if nil == Widget then
    _SP.Logger.LogError("cw_CharTutorialUI_CharInfo:SetWidget() Widget is nil")
    return
  end
  self.Widget = Widget
  self.RewardInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.RewardReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnRewardReleased)
  self.EnterButtonBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Go.OnClicked, self, self.OnClickedEnter)
end

function cw_CharTutorialUI_CharInfo:UnLoadWidget()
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
  for Index, v in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.ButtonBinds = {}
  self.Widget = nil
  self.DungeonID = nil
  self.CharacterID = nil
end

function cw_CharTutorialUI_CharInfo:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function cw_CharTutorialUI_CharInfo:GetWidget()
  return self.Widget
end

function cw_CharTutorialUI_CharInfo:SetDungeonID(DungeonID)
  self.DungeonID = DungeonID
  if self.DungeonID == nil then
    _SP.Logger.LogError("cw_CharTutorialUI_CharInfo:DungeonID is nil")
  end
  local CharacterID = self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterIDByDungeonID(DungeonID)
  if CharacterID then
    self.CharacterID = CharacterID
    local CharacterClientConfig = self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterClientConfigByCharacterID(CharacterID)
    if CharacterClientConfig then
      local ShowName = CharacterClientConfig.NameWithJob and _SP.MultiLanguageManager:GetLanguageTransData(CharacterClientConfig.NameWithJob) or ""
      local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.Widget.Text_RoleName, CharacterClientConfig.NameWithJob)
      if bHasTranslated then
        ShowName = TransContent
      end
      if self.PrtCtrl and self.PrtCtrl.PlayerDetailDataModule then
        local MainCharacterID = self.PrtCtrl.PlayerDetailDataModule:GetCurrentMainCharacterID()
        local FamilyCharacterID = self.PrtCtrl.PlayerDetailDataModule:GetCurrentFamilyCharacterID()
        if CharacterID == MainCharacterID then
          local PlayerInfo = _SP.NetWork:GetPlayerInfo()
          if nil ~= PlayerInfo and nil ~= PlayerInfo.role_name then
            ShowName = UE.USPFunctionLibrary.FormatText_CPP(ShowName, PlayerInfo.role_name)
          end
        elseif CharacterID == FamilyCharacterID then
          local PlayerInfo = _SP.NetWork:GetPlayerInfo()
          if nil ~= PlayerInfo and nil ~= PlayerInfo.second_role_name then
            ShowName = UE.USPFunctionLibrary.FormatText_CPP(ShowName, PlayerInfo.second_role_name)
          end
        end
        local HeadIcon = self.PrtCtrl.PlayerDetailDataModule:GetCharacterHeadIconFromTable(CharacterID)
        if nil ~= HeadIcon then
          self.PrtCtrl.IconLoader:LoadIcon(HeadIcon, self, self.PrtCtrl.OnLoadIcon, self.Widget.Icon_Head)
        end
      end
      self.Widget.Text_RoleName:SetText(ShowName)
    else
      _SP.Logger.LogWarn("cw_CharTutorialUI_CharInfo:OnCharTutorialInitialized: CharacterClientTable is nil CharacterID : " .. CharacterID)
    end
  else
    local DungeonName = self.PrtCtrl.CharTutorialUIDataSystem:GetRepeatableDungeonsClientTableDungeonName(DungeonID)
    if DungeonName then
      local DungeonNameText = _SP.MultiLanguageManager:GetLanguageTransData(DungeonName)
      self.Widget.Text_RoleName:SetText(DungeonNameText)
    else
      self.Widget.Text_RoleName:SetText("")
      _SP.Logger.LogWarn("cw_CharTutorialUI_CharInfo:OnCharTutorialInitialized: DungeonName is nil ")
    end
    _SP.Logger.Log("cw_CharTutorialUI_CharInfo:OnCharTutorialInitialized: CharacterID is nil ")
  end
  self.AwardInfoList = self.PrtCtrl.CharTutorialUIDataSystem:GetAwardInfoListByDungeonID(DungeonID)
  local Length = _SP.SPUtil.CountTableNum(self.AwardInfoList)
  self.Widget.UniFallView_Item:BP_SetListItems(Length)
  self.Widget.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600028))
end

function cw_CharTutorialUI_CharInfo:GetDungeonID()
  return self.DungeonID
end

function cw_CharTutorialUI_CharInfo:OnRewardInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local AwardInfo = self.AwardInfoList[TableIndex]
  local ItemID = AwardInfo.ItemID
  local Num = AwardInfo.Num
  local IsFirstPass = self.PrtCtrl.CharTutorialSystem:IsDungeonFirstPass(self.DungeonID)
  local State = IsFirstPass and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.PrtCtrl.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, Num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  if self.ButtonBinds[TableIndex] == nil then
    self.ButtonBinds[TableIndex] = {}
    self.ButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:AwardItem_ButtonClickedEvent(TableIndex)
    end)
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function cw_CharTutorialUI_CharInfo:OnRewardReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function cw_CharTutorialUI_CharInfo:AwardItem_ButtonClickedEvent(TableIndex)
  local RewardIdList = {}
  for i, AwardInfo in ipairs(self.AwardInfoList) do
    table.insert(RewardIdList, AwardInfo.ItemID)
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = TableIndex}
  self.PrtCtrl.PopupSystem:OnShowPropsTips(args)
end

function cw_CharTutorialUI_CharInfo:OnClickedEnter()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010610014)
  local CharacterClientConfig = self.PrtCtrl.CharTutorialUIDataSystem:GetCharacterClientConfigByCharacterID(self.CharacterID)
  if CharacterClientConfig and CharacterClientConfig.Name then
    args.content = _SP.LocalizeUtil.FormatText(tips, _SP.MultiLanguageManager:GetLanguageTransData(CharacterClientConfig.Name))
    args.isNotShowClose = true
    
    function args.confirmCallBack()
      self.PrtCtrl:EnterCharTutorialByDungeonID(self.DungeonID)
    end
    
    function args.cancelCallBack()
    end
    
    self.PrtCtrl.PopupSystem:OnOpenDialog(args)
  else
    local DungeonName = self.PrtCtrl.CharTutorialUIDataSystem:GetRepeatableDungeonsClientTableDungeonName(self.DungeonID)
    if DungeonName then
      local DungeonNameText = _SP.MultiLanguageManager:GetLanguageTransData(DungeonName)
      args.content = _SP.LocalizeUtil.FormatText(tips, DungeonNameText)
      args.isNotShowClose = true
      
      function args.confirmCallBack()
        self.PrtCtrl:EnterCharTutorialByDungeonID(self.DungeonID)
      end
      
      function args.cancelCallBack()
      end
      
      self.PrtCtrl.PopupSystem:OnOpenDialog(args)
    end
  end
end

return cw_CharTutorialUI_CharInfo
