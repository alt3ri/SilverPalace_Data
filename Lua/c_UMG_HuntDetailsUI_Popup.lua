local c_UMG_HuntDetailsUI_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntDetailsUI_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Text_Name_NotAccepted_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TitleReward_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TitleReward_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Img_Level_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Click_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Previous_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Next_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBP.UMG_Common_Top_OnlyClose.UMG_Common_Btn_CloseGroup:WBPSetType_Static(1)
  local HuntDetailUIMoudle = self:GetOtherSubModule("HuntDetailUI")
  if not HuntDetailUIMoudle then
    _SP.Logger.LogWarn("c_UMG_HuntDetailUI_Main: HuntDetailUIMoudle is nil")
    return
  end
  self.HuntDetailUISystem = HuntDetailUIMoudle:GetSubModuleSystem("HuntDetailUISystem")
  if not self.HuntDetailUISystem then
    _SP.Logger.LogWarn("c_UMG_HuntDetailUI_Main: HuntDetailUISystem is nil")
    return
  end
  self.MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup: MonsterHuntModule is nil")
    return
  end
  self.HuntNetWorkSys = self.MonsterHuntModule:GetSubModuleSystem("Network")
  if not self.HuntNetWorkSys then
    _SP.Logger.LogError("[Hunt GM] c_UMG_HuntDetailsUI_Popup - HuntNetWorkSys\230\156\170\230\137\190\229\136\176")
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Reward_BtnBindList = {}
  self.InitRewardListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  self.ReleasedRewardListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Reward.BP_OnEntryReleased, self, self.ReleasedRewardList)
  self.Hunt_BtnBindList = {}
  self.InitHuntListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Avatar.BP_OnEntryInitialized, self, self.RefreshHuntList)
  self.ReleasedHuntListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Avatar.BP_OnEntryReleased, self, self.ReleasedHuntList)
end

function c_UMG_HuntDetailsUI_Popup:SafeUnRegister(ID)
  if ID then
    _SP.DelegateEntry:UnRegisterCppDelegate(ID)
  end
end

function c_UMG_HuntDetailsUI_Popup:OnUnInitialize()
  self.HuntDetailUISystem = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:SafeUnRegister(self.InitRewardListBindID)
  self:SafeUnRegister(self.ReleasedRewardListBindID)
  self:SafeUnRegister(self.InitHuntListBindID)
  self:SafeUnRegister(self.ReleasedHuntListBindID)
  self.InitRewardListBindID = nil
  self.ReleasedRewardListBindID = nil
  self.InitHuntListBindID = nil
  self.ReleasedHuntListBindID = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  for _, v in pairs(self.Hunt_BtnBindList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.Hunt_BtnBindList = nil
  for _, v in pairs(self.Reward_BtnBindList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.Clicked)
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v.ListDelegateID)
    end
  end
  self.Reward_BtnBindList = nil
  self.HuntDetailUISystem = nil
  self.MonsterHuntModule = nil
  self.HuntNetWorkSys = nil
  self.RewardList = nil
  self.HuntBagList = nil
  self.HuntID = nil
  self.CurSelectIndex = nil
  self.HuntBoardID = nil
  self.ContextType = nil
  self.PopupSystem = nil
end

function c_UMG_HuntDetailsUI_Popup:InitDetailLoadData(HuntID, HuntBoardID)
  self.ContextType = 1
  self:SetWidgetLuaBindingValue("Bottom_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Click:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100009))
  self.HuntBoardID = HuntBoardID
  self:UpdateHuntDetailContext(HuntID)
end

function c_UMG_HuntDetailsUI_Popup:OnShow()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_HuntDetailsUI_Popup:OnHidden()
end

function c_UMG_HuntDetailsUI_Popup:UpdateHuntDetailContext(HuntID)
  self.HuntID = HuntID
  local HuntData = self.HuntDetailUISystem:GetHuntTableData(HuntID)
  if not HuntData then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("UMG_HuntBillboardUI_Poster_Btn_Click_Visibility", UE.ESlateVisibility.Collapsed)
  local PosterWidget = self.WidgetBP.UMG_HuntBillboardUI_Poster
  PosterWidget.Img_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local DifficultyLevel = HuntData.Difficulty or 1
  local QualityIconPath = PosterWidget.QualityIconPathMap[DifficultyLevel]
  self.IconLoader:LoadIcon(QualityIconPath, self, self.OnLoadIcon, PosterWidget, "Img_Level")
  PosterWidget.CanvasPanel_BillboardLight:SetVisibility(3 == DifficultyLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_HuntBillboardUI_Poster_Text_Name_NotAccepted_Text", HuntData.NameID)
  local HuntIconPath = HuntData.HuntIconPath or ""
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArt_NotAccepted")
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArtBg")
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArt_NotAccepted_Fx", true)
  self:SetWidgetLuaBindingLocalizedText("Text_Introduction_Text", HuntData.DescID)
  self:SetWidgetLuaBindingLocalizedText("TitleReward_Text_Reward_Text", 1831100008)
  self.RewardList = HuntData.RewardShow or {}
  local ListNum = #self.RewardList
  self.WidgetBP.UniFallView_Reward:BP_ResetItems(ListNum)
  self:ShowMonsterDes()
  if HuntData.DecorationIsShow and (1 == HuntData.DecorationIsShow or HuntData.DecorationIsShow == true) then
    PosterWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    PosterWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_HuntDetailsUI_Popup:ShowMonsterDes()
  if not self.MonsterHuntModule then
    return
  end
  local HuntConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, self.HuntID)
  self.BossList = self.MonsterHuntModule:GetBossListInternal(HuntConfig)
  if 0 == #self.BossList then
    return
  end
end

function c_UMG_HuntDetailsUI_Popup:RefreshRewardList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local Reward = self.RewardList[LuaIndex]
  if not Reward then
    return
  end
  local ItemID = Reward[1] or 0
  local Count = Reward[2] or 0
  self.Reward_BtnBindList[LuaIndex] = {}
  self.Reward_BtnBindList[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, tostring(Count), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  self.Reward_BtnBindList[LuaIndex].Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.RewardClickedEvent, LuaIndex)
end

function c_UMG_HuntDetailsUI_Popup:ReleasedRewardList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.Reward_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Reward_BtnBindList[LuaIndex].Clicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.Reward_BtnBindList[LuaIndex].ListDelegateID)
    self.Reward_BtnBindList[LuaIndex] = nil
  end
end

function c_UMG_HuntDetailsUI_Popup:RewardClickedEvent(DelegateID, LuaIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("LandmarkPatrolRewardClickedEvent : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIDList = {}
  for _, v in pairs(self.RewardList) do
    table.insert(ItemIDList, v[1])
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = LuaIndex}
  PopupSystem:OnShowPropsTips(args)
end

function c_UMG_HuntDetailsUI_Popup:BindEvent_Btn_Click_ButtonClickedEvent()
  if 1 == self.ContextType then
    self.HuntNetWorkSys:ReqAcceptHunt(self.HuntID, 1, self.HuntBoardID)
  else
    self:HuntBagClickEvent()
  end
end

function c_UMG_HuntDetailsUI_Popup:HuntBagClickEvent()
  local HuntObject = self.MonsterHuntModule:GetHuntObject(self.HuntID)
  if not HuntObject then
    _SP.Logger.LogError("[Hunt GM] c_UMG_HuntDetailsUI_Popup - HuntObject\230\156\170\230\137\190\229\136\176, HuntID:" .. self.HuntID)
    return
  end
  if HuntObject:IsActive() then
    self:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    local HuntSource = self.MonsterHuntModule.OpenDetectiveHandbookSource
    self.MonsterHuntModule:OpenDetectiveHandbook(HuntSource.AcceptNotice)
  else
    local CurActiveHunt = self.MonsterHuntModule and self.MonsterHuntModule:GetCurrentHuntObject()
    if CurActiveHunt and not CurActiveHunt:IsCompleted() then
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1831100024)
      args.confirmCallBack = self.AcceptHunt
      args.cancelCallBack = self.OnClickCancel
      args.luaObject = self
      if self.PopupSystem then
        self.PopupSystem:OnOpenDialog(args)
      end
    else
      self:AcceptHunt()
    end
  end
end

function c_UMG_HuntDetailsUI_Popup:AcceptHunt()
  if self.HuntNetWorkSys and self.HuntID and self.HuntID > 0 then
    self.HuntNetWorkSys:ReqActivateHunt(self.HuntID)
  end
end

function c_UMG_HuntDetailsUI_Popup:OnClickCancel()
end

function c_UMG_HuntDetailsUI_Popup:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.HuntDetailUISystem then
    self.HuntDetailUISystem:TryExitSystem()
  end
end

function c_UMG_HuntDetailsUI_Popup:InitBagLoadData(InSelectIndex)
  self.ContextType = 2
  self:SetWidgetLuaBindingValue("Bottom_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local SourceMap = self.MonsterHuntModule:GetAllBagHuntObjects()
  local BagHuntIDList = self.MonsterHuntModule:GetAllBagHuntIDList()
  local BagList = {}
  local SelectIndex = InSelectIndex or 1
  for index, HuntID in pairs(BagHuntIDList) do
    local HuntObject = SourceMap[HuntID]
    if HuntObject then
      BagList[#BagList + 1] = SourceMap[HuntID]
      if not InSelectIndex and HuntObject:IsActive() then
        SelectIndex = index
      end
    end
  end
  self.HuntBagList = BagList
  self.CurSelectIndex = SelectIndex
  self:UpdateHuntBagList()
  self:UpdateHuntDetailBySelect(self.CurSelectIndex)
end

function c_UMG_HuntDetailsUI_Popup:UpdateHuntStatusContext(HuntID)
  if 2 ~= self.ContextType then
    return
  end
  local HuntObject = self.MonsterHuntModule:GetHuntObject(HuntID)
  if HuntObject and self.HuntID == HuntID then
    if HuntObject:IsActive() then
      self.WidgetBP.Btn_Click:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100037))
    else
      self.WidgetBP.Btn_Click:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100034))
    end
  end
end

function c_UMG_HuntDetailsUI_Popup:UpdateHuntDetailBySelect(SelectedIndex)
  local HuntObject = self.HuntBagList[SelectedIndex]
  if not HuntObject then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup - HuntObject\230\156\170\230\137\190\229\136\176, SelectedIndex:" .. SelectedIndex)
    return
  end
  local HuntID = HuntObject:GetHuntID()
  self:UpdateHuntDetailContext(HuntID)
  self:UpdateHuntStatusContext(HuntID)
  self.WidgetBP.UniFallView_Avatar:BP_ScrollItemIntoView(SelectedIndex - 1)
  self.WidgetBP.UniFallView_Avatar:BP_SetSelectedItem(SelectedIndex - 1)
end

function c_UMG_HuntDetailsUI_Popup:UpdateHuntBagList()
  self.WidgetBP.UniFallView_Avatar:BP_ResetItems(#self.HuntBagList)
end

function c_UMG_HuntDetailsUI_Popup:RefreshHuntList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local HuntObject = self.HuntBagList[LuaIndex]
  if not HuntObject then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup - HuntObject\230\156\170\230\137\190\229\136\176, LuaIndex:" .. LuaIndex)
    return
  end
  local HuntID = HuntObject:GetHuntID()
  local HuntData = self.HuntDetailUISystem:GetHuntTableData(HuntID)
  if not HuntData then
    return
  end
  local HuntIconPath = HuntData.HuntIconPath
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, Widget, "Icon_Avatar", true, HuntData.DecorationIsShow)
  local InputType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.CurSelectIndex == LuaIndex then
    self:UpdateSelectByWidget(Widget, InputType, true)
  else
    self:UpdateSelectByWidget(Widget, InputType, false)
  end
  self.Hunt_BtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.HuntClickedEvent, LuaIndex)
end

function c_UMG_HuntDetailsUI_Popup:InitHuntOrFullBodyMaterial(AvatarWidget, Texture, DecorationIsShow)
  if AvatarWidget.AvatarBustBodyMaterial and AvatarWidget.AvatarFullBodyMaterial then
    local AvatarMaterial
    if DecorationIsShow then
      AvatarMaterial = AvatarWidget.AvatarFullBodyMaterial
    else
      AvatarMaterial = AvatarWidget.AvatarBustBodyMaterial
    end
    if AvatarMaterial then
      AvatarWidget.Icon_Avatar:SetBrushFromMaterial(AvatarMaterial)
      if AvatarWidget.Icon_Avatar then
        local imageMaterial = AvatarWidget.Icon_Avatar:GetDynamicMaterial()
        if imageMaterial and Texture then
          imageMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
        end
      end
    end
  end
end

function c_UMG_HuntDetailsUI_Popup:ReleasedHuntList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.Hunt_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Hunt_BtnBindList[LuaIndex])
    self.Hunt_BtnBindList[LuaIndex] = nil
  end
end

function c_UMG_HuntDetailsUI_Popup:HuntClickedEvent(DelegateID, LuaIndex)
  if self.CurSelectIndex == LuaIndex then
    return
  end
  self:UpdateSelect(LuaIndex, self.CurSelectIndex)
  self.CurSelectIndex = LuaIndex
  self:UpdateHuntDetailBySelect(LuaIndex)
end

function c_UMG_HuntDetailsUI_Popup:BindEvent_Btn_Previous_ButtonClickedEvent()
  if 1 == self.CurSelectIndex then
    return
  end
  local OldIndex = self.CurSelectIndex
  self.CurSelectIndex = self.CurSelectIndex - 1
  self:UpdateSelect(self.CurSelectIndex, OldIndex)
  self:UpdateHuntDetailBySelect(self.CurSelectIndex)
end

function c_UMG_HuntDetailsUI_Popup:BindEvent_Btn_Next_ButtonClickedEvent()
  if self.CurSelectIndex == #self.HuntBagList then
    return
  end
  local OldIndex = self.CurSelectIndex
  self.CurSelectIndex = self.CurSelectIndex + 1
  self:UpdateSelect(self.CurSelectIndex, OldIndex)
  self:UpdateHuntDetailBySelect(self.CurSelectIndex)
end

function c_UMG_HuntDetailsUI_Popup:UpdateSelect(NewIndex, OldIndex)
  local InputType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local OldWidget = self.WidgetBP.UniFallView_Avatar:GetEntryWidgetFromItem(OldIndex - 1)
  self:UpdateSelectByWidget(OldWidget, InputType, false)
  local NewWidget = self.WidgetBP.UniFallView_Avatar:GetEntryWidgetFromItem(NewIndex - 1)
  self:UpdateSelectByWidget(NewWidget, InputType, true)
end

function c_UMG_HuntDetailsUI_Popup:OnInputDeviceChanged(InputType)
  if self.CurSelectIndex then
    local Widget = self.WidgetBP.UniFallView_Avatar:GetEntryWidgetFromItem(self.CurSelectIndex - 1)
    self:UpdateSelectByWidget(Widget, InputType, true)
  end
end

function c_UMG_HuntDetailsUI_Popup:UpdateSelectByWidget(Widget, InputType, IsVisible)
  if Widget then
    if 2 == InputType then
      local AnimationFunc = IsVisible and "PlayAnimation" or "PlayAnimationReverse"
      Widget.Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Focus[AnimationFunc](Widget.Focus, Widget.Focus.Focus)
      Widget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local VisibilityValue = IsVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
      Widget.Selected:SetVisibility(VisibilityValue)
      Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_HuntDetailsUI_Popup:OnLoadIcon(TargetTexture, Widget, WidgetName, IsDynMat, DecorationIsShow)
  if not TargetTexture then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    if not IsDynMat then
      Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
    elseif "Icon_Avatar" == WidgetName then
      self:InitHuntOrFullBodyMaterial(Widget, TargetTexture, DecorationIsShow)
    else
      local DynMat = Widget[WidgetName]:GetDynamicMaterial()
      if DynMat then
        DynMat:SetTextureParameterValue("MaskTexture", TargetTexture)
      end
    end
  end
end

function c_UMG_HuntDetailsUI_Popup:SetVisibilitySafe(Widget, Vis)
  if Widget and Widget:GetVisibility() ~= Vis then
    Widget:SetVisibility(Vis)
  end
end

function c_UMG_HuntDetailsUI_Popup:OnLoadListIcon(Texture, Index, WidgetList, ChildName)
  if not Texture or not WidgetList then
    return
  end
  local Widget = WidgetList:GetEntryWidgetFromItem(Index)
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_HuntDetailsUI_Popup:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return "\230\151\160\233\133\141\231\189\174"
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or "\233\133\141\231\189\174\233\148\153\232\175\175"
end

return c_UMG_HuntDetailsUI_Popup
