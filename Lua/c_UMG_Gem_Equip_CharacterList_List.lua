local c_UMG_Gem_Equip_CharacterList_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_CharacterList_List:OnInitialize()
  self.GemUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.CharacterNum = 4
  self.CharacterGemNum = 3
  self.HighLightGuideCheck = false
  self.UniFallViewGemHandle = {}
  self.UniFallViewGemReleasedHandle = {}
  self.Binds_BtnOnClick = {}
  self.Binds_BtnFocusOnClick = {}
  self.Binds_BtnOnHover = {}
  self.Binds_BtnOnUnHover = {}
  self.Binds_BtnOnPress = {}
  self.Binds_BtnOnRelease = {}
  self.Binds_BtnIndexAndWidget = {}
  self.initSlotCount = 0
  self.RefreshGemPanelHandle = self.GemUISystem.OnEventRefreshGemPanel:Register(self, self.RefreshTeamInfo)
  self.NavigationNotifyListHandle = self.GemUISystem.OnEventGemNavigationNotify:Register(self, self.SetNaivgationToCharacterList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_List : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_List : CharacterDataSystem is nil")
    return
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnUnInitialize()
  if self.RefreshGemPanelHandle then
    self.GemUISystem.OnEventRefreshGemPanel:UnRegister(self.RefreshGemPanelHandle)
    self.RefreshGemPanelHandle = nil
  end
  if self.NavigationNotifyListHandle then
    self.GemUISystem.OnEventGemNavigationNotify:UnRegister(self.NavigationNotifyListHandle)
    self.NavigationNotifyListHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  if self.Bind_GemListFinished then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_GemListFinished)
    self.Bind_GemListFinished = nil
  end
  for _, v in pairs(self.Binds_BtnOnClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnOnClick = {}
  for _, v in pairs(self.Binds_BtnFocusOnClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnFocusOnClick = {}
  for _, v in pairs(self.Binds_BtnOnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnOnHover = {}
  for _, v in pairs(self.Binds_BtnOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnOnUnHover = {}
  for _, v in pairs(self.Binds_BtnOnPress) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnOnPress = {}
  for _, v in pairs(self.Binds_BtnOnRelease) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Binds_BtnOnRelease = {}
  for _, v in pairs(self.UniFallViewGemHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.UniFallViewGemHandle = {}
  for _, v in pairs(self.UniFallViewGemReleasedHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.UniFallViewGemReleasedHandle = {}
  self.Binds_BtnIndexAndWidget = {}
end

function c_UMG_Gem_Equip_CharacterList_List:OnShow()
  self:InitStaticTrans()
  self:RefreshTeamInfo()
end

function c_UMG_Gem_Equip_CharacterList_List:InitStaticTrans()
end

function c_UMG_Gem_Equip_CharacterList_List:OnHidden()
end

function c_UMG_Gem_Equip_CharacterList_List:GetWidgetByCharacterID(HighLightCharacterID)
  local TeamInfo = self.GemUISystem:GetPreviewTeamInfo()
  if not TeamInfo then
    return nil
  end
  for Index, InstID in pairs(TeamInfo.Characters) do
    local CharacterID = self.CharacterDataSystem:GetCharacterIDByInstID(InstID)
    if CharacterID > 0 then
      local Widget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(Index - 1)
      if Widget then
        return Widget
      else
        return nil
      end
    end
  end
  return nil
end

function c_UMG_Gem_Equip_CharacterList_List:GetWidgetByCharacterIDCheck(HighLightCharacterID)
end

function c_UMG_Gem_Equip_CharacterList_List:OnClickedButtonGem(CharacterIndex, GemIndex, IsClickedByUser, NotPlayAudio, notPlayAnim)
  if not NotPlayAudio then
  end
  if self.HighLightGuideCheck then
    self.ParentSubModule:OnGuideAction("GemGuide_Step3")
    self.HighLightGuideCheck = false
  end
  local CharIndex, SlotIndex = self.GemUISystem:FindSelectedCharacterGemSlot()
  local curCharacterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharIndex - 1)
  if curCharacterWidget then
    local curGemWidget = curCharacterWidget.UniFallView_SlotList:GetEntryWidgetFromItem(SlotIndex - 1)
    if curGemWidget then
      self:SetWidgetVisible(curGemWidget.Image_Bg_Selected, false)
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        self:SetWidgetVisible(curGemWidget.Image_Selected, false)
      else
        self:SetWidgetVisible(curGemWidget.Overlay_Focus, false)
        self:SetWidgetVisible(curGemWidget.Image_Selected, false)
      end
    end
  end
  if 0 ~= CharacterIndex then
    local selectCharacterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
    if selectCharacterWidget then
      local selectGemWidget = selectCharacterWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
      if selectGemWidget then
        self:SetWidgetVisible(selectGemWidget.Image_Bg_Selected, true)
        if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
          self:SetWidgetVisible(selectGemWidget.Image_Selected, true)
        else
          if not notPlayAnim then
            selectGemWidget:PlayAnimation(selectGemWidget.Select)
          end
          self:SetWidgetVisible(selectGemWidget.Overlay_Focus, false)
          self:SetWidgetVisible(selectGemWidget.Image_Selected, true)
        end
      end
    end
  end
  self.GemUISystem:SwitchCharacterGemSlot(CharacterIndex, GemIndex, IsClickedByUser)
  _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnClickedButtonItem " .. CharacterIndex .. " " .. GemIndex)
end

function c_UMG_Gem_Equip_CharacterList_List:OnHoveredButtonGem(CharacterIndex, GemIndex)
  _SP.Logger.LogFormat("c_UMG_Gem_Equip_CharacterList_List:DragTest OnHoveredButtonGem!!!")
  local ListItemWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not ListItemWidget then
    return
  end
  local ChildWidget = ListItemWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    if self.GemUISystem:IsInDragMode() then
      _SP.Logger.LogFormat("c_UMG_Gem_Equip_CharacterList_List:DragTest OnHoveredButtonGem IsInDragMode!!!")
      self.GemUISystem:DragToCharacterList(CharacterIndex, GemIndex)
      self.GemUISystem.LastHoverBtn = ChildWidget.Button_Click
    end
    ChildWidget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ChildWidget:PlayAnimation(ChildWidget.Hover)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnUnHoveredButtonGem(CharacterIndex, GemIndex)
  _SP.Logger.LogFormat("c_UMG_Gem_Equip_CharacterList_List:DragTest OnUnHoveredButtonGem!!!")
  local ListItemWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not ListItemWidget then
    return
  end
  local ChildWidget = ListItemWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    if self.GemUISystem:IsInDragMode() then
      _SP.Logger.LogFormat("c_UMG_Gem_Equip_CharacterList_List:DragTest OnUnHoveredButtonGem IsInDragMode!!!")
      self.GemUISystem:ClearDragTo()
    end
    ChildWidget:PlayAnimationReverse(ChildWidget.Hover)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnPressedButtonGem(CharacterIndex, GemIndex)
  local ListItemWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not ListItemWidget then
    return
  end
  local ChildWidget = ListItemWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget:PlayAnimation(ChildWidget.Pressed)
    local GemEquipLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip")
    if GemEquipLuaObject then
      local teamGemInfo = self.GemUISystem:GetPreviewTeamGemInfo()
      local characterGemInfo = teamGemInfo[CharacterIndex]
      local gemSlotInfo = characterGemInfo[GemIndex]
      if 0 ~= gemSlotInfo.GemID and self.GemUISystem:CheckCharacterGemCanDragByGemID(gemSlotInfo.GemID) then
        local gemIconPath = self.GemUISystem:OnGetIconByGemID(gemSlotInfo.GemID)
        GemEquipLuaObject:OnPressedDragWidget(gemIconPath, UE.EDragDirection.All)
        self.GemUISystem:DragFromCharacterList(gemSlotInfo.GemID, CharacterIndex, GemIndex)
      end
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnOnReleasedButtonGem(CharacterIndex, GemIndex)
  local ListItemWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not ListItemWidget then
    return
  end
  local ChildWidget = ListItemWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget:PlayAnimationReverse(ChildWidget.Pressed)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnTeamGemEntryInitialized(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnTeamGemEntryInitialized init " .. curCharacterIndex .. " " .. Index)
  local curIndex = curCharacterIndex * self.CharacterGemNum + Index
  if self.Binds_BtnIndexAndWidget[curIndex] ~= Widget then
    if self.Binds_BtnOnClick[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnClick[curIndex])
      self.Binds_BtnOnClick[curIndex] = nil
    end
    if self.Binds_BtnFocusOnClick[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnFocusOnClick[curIndex])
      self.Binds_BtnFocusOnClick[curIndex] = nil
    end
    if self.Binds_BtnOnHover[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnHover[curIndex])
      self.Binds_BtnOnHover[curIndex] = nil
    end
    if self.Binds_BtnOnUnHover[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnUnHover[curIndex])
      self.Binds_BtnOnUnHover[curIndex] = nil
    end
    if self.Binds_BtnOnPress[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnPress[curIndex])
      self.Binds_BtnOnPress[curIndex] = nil
    end
    if self.Binds_BtnOnRelease[curIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnRelease[curIndex])
      self.Binds_BtnOnRelease[curIndex] = nil
    end
  end
  if Widget then
    self:SetWidgetVisible(Widget.Image_Selected, false)
    self:SetWidgetVisible(Widget.Image_Bg_Selected, false)
    self:SetWidgetVisible(Widget.Image_Hover, false)
    local Image_Bg_Vis, Image_Empty_Vis, Image_JeweledIcon_Vis, Image_Bg_Highlight_Vis = false, false, false, false
    local teamGemInfo = self.GemUISystem:GetPreviewTeamGemInfo()
    local characterGemInfo = teamGemInfo[curCharacterIndex]
    local gemSlotInfo = characterGemInfo[Index]
    local TeamInfo = self.GemUISystem:GetPreviewTeamInfo()
    local CharacterID = TeamInfo.Characters[curCharacterIndex]
    local hasCharacter = 0 ~= CharacterID
    if self.Binds_BtnIndexAndWidget[curIndex] ~= Widget then
      self.Binds_BtnOnClick[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, function()
        self:OnClickedButtonGem(curCharacterIndex, Index, true)
      end)
      self.Binds_BtnFocusOnClick[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_FocusClick.OnClicked, self, function()
        if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
          self.GemUISystem:FocusToGemList()
        end
      end)
      self.Binds_BtnOnHover[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, function()
        self:OnHoveredButtonGem(curCharacterIndex, Index)
      end)
      self.Binds_BtnOnUnHover[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnHovered, self, function()
        self:OnUnHoveredButtonGem(curCharacterIndex, Index)
      end)
      self.Binds_BtnOnPress[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnPressed, self, function()
        self:OnPressedButtonGem(curCharacterIndex, Index)
      end)
      self.Binds_BtnOnRelease[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnReleased, self, function()
        self:OnOnReleasedButtonGem(curCharacterIndex, Index)
      end)
      self.Binds_BtnIndexAndWidget[curIndex] = Widget
    end
    if not gemSlotInfo or 0 == gemSlotInfo.GemID then
      if hasCharacter then
        Widget.Button_Click:SetVisibility(UE.ESlateVisibility.Visible)
        Image_Bg_Vis = true
      else
        Image_Empty_Vis = true
        Widget.Button_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      Image_JeweledIcon_Vis = true
      Widget.Button_Click:SetVisibility(UE.ESlateVisibility.Visible)
      local gemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
      local gemIconPath = self.GemUISystem:OnGetIconByGemID(gemSlotInfo.GemID)
      self.IconLoader:LoadIcon(gemIconPath, self, self.OnGemLoadIcon, curCharacterIndex, Index)
      local curGemInfo = self.GemUISystem:GetGemInfoByGemID(gemSlotInfo.GemID)
      if hasCharacter and curGemInfo.canUse then
        gemIconM:SetScalarParameterValue("Desaturation", 0)
        Image_Bg_Highlight_Vis = true
      else
        gemIconM:SetScalarParameterValue("Desaturation", 1)
        Image_Bg_Vis = true
      end
    end
    self:SetWidgetVisible(Widget.Image_Bg, Image_Bg_Vis)
    self:SetWidgetVisible(Widget.Image_Empty, Image_Empty_Vis)
    self:SetWidgetVisible(Widget.Image_JeweledIcon, Image_JeweledIcon_Vis)
    self:SetWidgetVisible(Widget.SizeBox_JeweledIcon, Image_JeweledIcon_Vis)
    self:SetWidgetVisible(Widget.Image_Bg_Highlight, Image_Bg_Highlight_Vis)
    self.initSlotCount = self.initSlotCount + 1
    if self.initSlotCount >= self.CharacterNum * self.CharacterGemNum then
      self.initSlotCount = 0
      if self.GemUISystem.isHardRefresh then
        self:OnClickedButtonGem(self.GemUISystem:FindFirstValidCharacterGemSlot())
      else
        self:OnClickedButtonGem(self.GemUISystem:FindSelectedCharacterGemSlot())
      end
      self.HighLightGuideCheck = true
    end
    _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnTeamGemEntryInitialized finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnTeamGemRefreshed(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnTeamGemRefreshed init " .. curCharacterIndex .. " " .. Index)
  if Widget then
    self:SetWidgetVisible(Widget.Image_Selected, false)
    self:SetWidgetVisible(Widget.Image_Bg_Selected, false)
    self:SetWidgetVisible(Widget.Image_Hover, false)
    local Image_Bg_Vis, Image_Empty_Vis, Image_JeweledIcon_Vis, Image_Bg_Highlight_Vis = false, false, false, false
    local teamGemInfo = self.GemUISystem:GetPreviewTeamGemInfo()
    local characterGemInfo = teamGemInfo[curCharacterIndex]
    local gemSlotInfo = characterGemInfo[Index]
    local TeamInfo = self.GemUISystem:GetPreviewTeamInfo()
    local CharacterID = TeamInfo.Characters[curCharacterIndex]
    local hasCharacter = 0 ~= CharacterID
    local GemCanUse = 0
    if not gemSlotInfo or 0 == gemSlotInfo.GemID then
      if hasCharacter then
        Widget.Button_Click:SetVisibility(UE.ESlateVisibility.Visible)
        Image_Bg_Vis = true
      else
        Image_Empty_Vis = true
        Widget.Button_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      Image_JeweledIcon_Vis = true
      Widget.Button_Click:SetVisibility(UE.ESlateVisibility.Visible)
      local gemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
      local gemIconPath = self.GemUISystem:OnGetIconByGemID(gemSlotInfo.GemID)
      self.IconLoader:LoadIcon(gemIconPath, self, self.OnGemLoadIcon, curCharacterIndex, Index)
      local curGemInfo = self.GemUISystem:GetGemInfoByGemID(gemSlotInfo.GemID)
      if hasCharacter and curGemInfo.canUse then
        gemIconM:SetScalarParameterValue("Desaturation", 0)
        Image_Bg_Highlight_Vis = true
        GemCanUse = gemSlotInfo.GemID
      else
        gemIconM:SetScalarParameterValue("Desaturation", 1)
        Image_Bg_Vis = true
      end
    end
    if self.preGemCanUseMap[curCharacterIndex][Index] and self.preGemCanUseMap[curCharacterIndex][Index] ~= GemCanUse and 0 ~= GemCanUse then
      Widget:PlayAnimation(Widget.Activate_In)
    end
    self.preGemCanUseMap[curCharacterIndex][Index] = GemCanUse
    self:SetWidgetVisible(Widget.Image_Bg, Image_Bg_Vis)
    self:SetWidgetVisible(Widget.Image_Empty, Image_Empty_Vis)
    self:SetWidgetVisible(Widget.Image_JeweledIcon, Image_JeweledIcon_Vis)
    self:SetWidgetVisible(Widget.SizeBox_JeweledIcon, Image_JeweledIcon_Vis)
    self:SetWidgetVisible(Widget.Image_Bg_Highlight, Image_Bg_Highlight_Vis)
    self.initSlotCount = self.initSlotCount + 1
    if self.initSlotCount >= self.CharacterNum * self.CharacterGemNum then
      self.initSlotCount = 0
      if self.GemUISystem.isHardRefresh then
        local CharIndex, SlotIndex = self.GemUISystem:FindFirstValidCharacterGemSlot()
        self:OnClickedButtonGem(CharIndex, SlotIndex, false, true, true)
      else
        local CharIndex, SlotIndex = self.GemUISystem:FindSelectedCharacterGemSlot()
        self:OnClickedButtonGem(CharIndex, SlotIndex, false, true, true)
      end
      self.HighLightGuideCheck = true
    end
    _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnTeamGemRefreshed finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnTeamGemEntryReleased(DelegateID, Index, Widget)
  local curIndex = Index + 1
  if self.Binds_BtnOnClick[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnClick[curIndex])
    self.Binds_BtnOnClick[curIndex] = nil
  end
  if self.Binds_BtnFocusOnClick[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnFocusOnClick[curIndex])
    self.Binds_BtnFocusOnClick[curIndex] = nil
  end
  if self.Binds_BtnOnHover[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnHover[curIndex])
    self.Binds_BtnOnHover[curIndex] = nil
  end
  if self.Binds_BtnOnUnHover[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnUnHover[curIndex])
    self.Binds_BtnOnUnHover[curIndex] = nil
  end
  if self.Binds_BtnOnPress[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnPress[curIndex])
    self.Binds_BtnOnPress[curIndex] = nil
  end
  if self.Binds_BtnOnRelease[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnRelease[curIndex])
    self.Binds_BtnOnRelease[curIndex] = nil
  end
  self.Binds_BtnIndexAndWidget[curIndex] = nil
end

function c_UMG_Gem_Equip_CharacterList_List:RefreshGemListFinished()
  local TempTab = self.GemUISystem:GetRefreshAnimationName()
  if TempTab then
    for _, info in pairs(TempTab) do
      local GemListWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(info.CharacterIndex - 1)
      if GemListWidget then
        if info.UMGName == "UMG_Germ_Equip_CharacterListItem" then
          GemListWidget:PlayAnimation(GemListWidget[info.AnimName])
        elseif info.UMGName == "UMG_Gem_Equip_SlotListItem" then
          local GemSlotIndexWidget = GemListWidget.UniFallView_SlotList:GetEntryWidgetFromItem(info.GemSlotIndex - 1)
          if GemSlotIndexWidget then
            GemSlotIndexWidget:PlayAnimation(GemSlotIndexWidget[info.AnimName])
          end
        end
      end
    end
  end
  self.GemUISystem:ClearRefreshAnimationNam()
  self:UpdateGamePadSelect()
end

function c_UMG_Gem_Equip_CharacterList_List:UpdateGamePadSelect()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local CharIndex, SlotIndex = self.GemUISystem:FindSelectedCharacterGemSlot()
    local SelectCharIndex = math.max(CharIndex - 1, 0)
    local SelectSlotIndex = math.max(SlotIndex - 1, 0)
    local selectCharacterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(SelectCharIndex)
    if selectCharacterWidget and selectCharacterWidget.UniFallView_SlotList then
      self.WidgetBP.UniFallView_SlotList:BP_SetSelectedItem(SelectCharIndex)
      selectCharacterWidget.UniFallView_SlotList:BP_SetSelectedItem(SelectSlotIndex)
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnEntryInitialized init " .. Index)
  if Widget then
    local TeamInfo = self.GemUISystem:GetPreviewTeamInfo()
    if not TeamInfo then
      return
    end
    local CharacterID = TeamInfo.Characters[Index]
    if not CharacterID or 0 == CharacterID then
      Widget.WidgetSwitcher_CharacterState:SetActiveWidgetIndex(1)
      self:SetWidgetVisible(Widget.Image_Icon_Attribute, false)
    else
      Widget.WidgetSwitcher_CharacterState:SetActiveWidgetIndex(0)
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
      local elementIconPath = self.GemUISystem:OnGetIconColorByElementType(roleBaseInfo.Element_Type)
      self.IconLoader:LoadIcon(elementIconPath, self, self.OnElementLoadIcon, Index)
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
      local headIconPath = self.GemUISystem:GetCharacterCardIcon(roleBaseInfo.character_id)
      if headIconPath then
        self.IconLoader:LoadIcon(headIconPath, self, self.OnListLoadMaterialIcon, self.WidgetBP.UniFallView_SlotList, Index, "Image_HeadIcon", "BaseTexture")
      end
    end
    local allMatch = self.GemUISystem:CheckCharacterGemAllMatchByIndex(Index)
    if allMatch then
      self:SetWidgetVisible(Widget.Image_Bg, false)
      if Widget.OverlayAnim:IsVisible() == false or DelegateID then
        Widget.OverlayAnim:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget:PlayAnimation(Widget.Activation_In)
      end
    else
      self:SetWidgetVisible(Widget.OverlayAnim, false)
      self:SetWidgetVisible(Widget.Image_Bg, true)
    end
    if self.UniFallViewGemHandle[Index] then
      self:RefreshCharacterGemInfo(Widget, Index)
    else
      self.UniFallViewGemHandle[Index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_SlotList.BP_OnEntryInitialized, self, self.OnTeamGemEntryInitialized, Index)
      self.UniFallViewGemReleasedHandle[Index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_SlotList.BP_OnEntryReleased, self, self.OnTeamGemEntryReleased, Index)
      self.preGemCanUseMap[Index] = {}
      Widget.UniFallView_SlotList:BP_SetListItems(3)
    end
    _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : OnEntryInitialized finish " .. Index)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnEntryReleased(DelegateID, Index, Widget)
  local curIndex = Index + 1
  if self.UniFallViewGemHandle[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewGemHandle[curIndex])
    self.UniFallViewGemHandle[curIndex] = nil
  end
  if self.UniFallViewGemReleasedHandle[curIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewGemReleasedHandle[curIndex])
    self.UniFallViewGemReleasedHandle[curIndex] = nil
  end
end

function c_UMG_Gem_Equip_CharacterList_List:RefreshCharacterGemInfo(CharWidget, curCharacterIndex)
  local SlotList = CharWidget.UniFallView_SlotList
  local ItemsNum = SlotList:GetListItems()
  for j = 1, ItemsNum do
    local Widget = SlotList:GetEntryWidgetFromItem(j - 1)
    if Widget then
      self:OnTeamGemRefreshed(nil, j - 1, Widget, curCharacterIndex)
    end
  end
  self:UpdateGamePadSelect()
end

function c_UMG_Gem_Equip_CharacterList_List:RefreshTeamInfo(bHardRefresh)
  local TeamInfo = self.GemUISystem:GetPreviewTeamInfo()
  if TeamInfo then
    local CharactersNum = #TeamInfo.Characters
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamName", TeamInfo.TeamName)
    if self.UniFallViewHandle then
      self:RefreshCharacterListInfo(bHardRefresh)
    else
      self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SlotList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
      self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SlotList.BP_OnEntryReleased, self, self.OnEntryReleased)
      self.Bind_GemListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_SlotList.BP_OnListInitFinished, self, self.RefreshGemListFinished)
      _SP.Logger.Log("c_UMG_Gem_Equip_CharacterList_List : RefreshTeamInfo character num " .. CharactersNum)
      local SlotList = self.WidgetBP.UniFallView_SlotList
      self.preGemCanUseMap = {}
      SlotList:BP_SetListItems(4)
      self.initSlotCount = 0
    end
    if self.GemUISystem:CheckRecommendGem() then
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("RecommendBtnIndex", 0)
    else
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("RecommendBtnIndex", 1)
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:RefreshCharacterListInfo(bHardRefresh)
  local SlotList = self.WidgetBP.UniFallView_SlotList
  local ItemsNum = SlotList:GetListItems()
  for i = 1, ItemsNum do
    local Widget = SlotList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      if bHardRefresh then
        self.preGemCanUseMap[i] = {}
      end
      self:OnEntryInitialized(nil, i - 1, Widget)
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:CharListItemEquipCompleted(CharListItemIndex)
  local SlotList = self.WidgetBP.UniFallView_SlotList
  local CurWidget = SlotList:GetEntryWidgetFromItem(CharListItemIndex - 1)
  if CurWidget then
    CurWidget:PlayAnimation(CurWidget.Activation_In)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:CharListItemEquipCompletedCancel(CharListItemIndex)
  local SlotList = self.WidgetBP.UniFallView_SlotList
  local CurWidget = SlotList:GetEntryWidgetFromItem(CharListItemIndex - 1)
  if CurWidget then
    CurWidget:PlayAnimation(CurWidget.Activation_Out)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:SetWidgetVisible(WidgetObj, bShow)
  if WidgetObj:IsVisible() ~= bShow then
    if bShow then
      WidgetObj:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      WidgetObj:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:OnElementLoadIcon(Texture, CharacterIndex)
  local ImgWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not ImgWidget then
    return
  end
  ImgWidget.Image_Icon_Attribute:SetBrushFromTexture(Texture, false)
  self:SetWidgetVisible(ImgWidget.Image_Icon_Attribute, true)
end

function c_UMG_Gem_Equip_CharacterList_List:OnGemLoadIcon(Texture, CharacterIndex, GemIndex)
  local CharacterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not CharacterWidget then
    return
  end
  local GemWidget = CharacterWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if not GemWidget then
    return
  end
  local gemIconM = GemWidget.Image_JeweledIcon:GetDynamicMaterial()
  gemIconM:SetTextureParameterValue("BaseTexture", Texture)
end

function c_UMG_Gem_Equip_CharacterList_List:OnListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Gem_Equip_CharacterList_List:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    self.GemUISystem:SetGemNavigation(false)
    return true
  end
  return false
end

function c_UMG_Gem_Equip_CharacterList_List:SetNaivgationToCharacterList(bToCharacterList, curSelectGemInfo)
  local NavCharacterIndex = curSelectGemInfo.CharacterIndex - 1
  local NavGemSlotIndex = curSelectGemInfo.GemSlotIndex - 1
  if nil == NavCharacterIndex or NavCharacterIndex < 0 or true ~= bToCharacterList then
    return
  end
  if nil == NavGemSlotIndex or NavGemSlotIndex <= 0 then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_SlotList, NavCharacterIndex, true)
    return
  end
  local GemListWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(NavCharacterIndex)
  if nil == GemListWidget then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_SlotList, NavCharacterIndex, true)
    return
  end
  if _SP.UIManager:SetNextNavigationTo(GemListWidget.UniFallView_SlotList, NavGemSlotIndex) == false then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_SlotList, NavCharacterIndex, true)
  end
end

function c_UMG_Gem_Equip_CharacterList_List:RefreshCanDragInSlot()
  local CanDragInSlotTable = self.GemUISystem:GetCanDragInSlotTable()
  for i = 1, 4 do
    if not CanDragInSlotTable[i] then
      CanDragInSlotTable[i] = {}
    end
    for j = 1, 3 do
      local characterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(i - 1)
      local gemWidget = characterWidget.UniFallView_SlotList:GetEntryWidgetFromItem(j - 1)
      if CanDragInSlotTable[i][j] and true == CanDragInSlotTable[i][j] then
        gemWidget.Fx_Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        gemWidget.Fx_Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Gem_Equip_CharacterList_List:SetDragFromIcon(bShow, CharacterIndex, GemIndex)
  local CharacterWidget = self.WidgetBP.UniFallView_SlotList:GetEntryWidgetFromItem(CharacterIndex - 1)
  if not CharacterWidget then
    return
  end
  local GemWidget = CharacterWidget.UniFallView_SlotList:GetEntryWidgetFromItem(GemIndex - 1)
  if not GemWidget then
    return
  end
  if bShow then
    GemWidget.SizeBox_JeweledIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    GemWidget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    GemWidget.SizeBox_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    GemWidget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Gem_Equip_CharacterList_List
