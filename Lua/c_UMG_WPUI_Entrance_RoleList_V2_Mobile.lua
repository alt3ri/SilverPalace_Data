local c_UMG_WPUI_Entrance_RoleList_V2_Mobile = _SP.MakeClass("Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_RoleList_V2")

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnInitialize()
  c_UMG_WPUI_Entrance_RoleList_V2_Mobile.Super.OnInitialize(self)
  self.CurSelectCharacterID = nil
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnClickCharacter(DelegateID, Index, CharacterInstID)
  self:OnSelectCharacter(CharacterInstID)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnSelectCharacter(CharacterID)
  if self.CurSelectCharacterID and self.CurSelectCharacterID == CharacterID then
    local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[self.CurSelectCharacterID]
    if curCharacterID2Slot then
      self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
      self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      if 1 == curCharacterID2Slot.Slot and self.CurSelectCharacterID and self.CurSelectCharacterID > 0 then
        self:UpdateCharacterDetail(self.CurSelectCharacterID)
      end
    elseif self.TeamSystem.hasNextSlot then
      self:PlayAnimation("RoleSelect")
      self.TeamSystem:InsertCharacterToWantedTeamInfo(self.TeamSystem.NextSlot, self.CurSelectCharacterID, true)
      self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    return
  end
  self:PlayAnimation("Switch_In")
  self.WidgetBP.TeamAdd_Details:PlayAnimation(self.WidgetBP.TeamAdd_Details.Switch_In)
  self.WidgetBP.TeamAdd_Support:PlayAnimation(self.WidgetBP.TeamAdd_Support.Switch_In)
  self.CurSelectCharacterID = CharacterID
  self:UpdateCharacterDetail(CharacterID)
  self:UpdateMobileBtnState()
  self:UpdateTeamIconList(true)
  self:UpdateCharacterIconSelect()
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:UpdateCharacterIconSelect()
  for i = 1, #(self.AllCharacterInfo or {}) do
    local CharacterInfo = self.AllCharacterInfo[i]
    local characterWidget = self.WidgetBP.UniFallView_Role:GetEntryWidgetFromItem(i - 1)
    if characterWidget then
      if CharacterInfo then
        characterWidget:WBPSetSelect(self.CurSelectCharacterID and self.CurSelectCharacterID == CharacterInfo.characterID)
      else
        characterWidget:WBPSetSelect(false)
      end
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnEntryCharacterInitialized(DelegateID, Index, Widget)
  c_UMG_WPUI_Entrance_RoleList_V2_Mobile.Super.OnEntryCharacterInitialized(self, DelegateID, Index, Widget)
  local CharacterInfo = self.AllCharacterInfo[Index + 1]
  if CharacterInfo then
    Widget:WBPSetSelect(self.CurSelectCharacterID and self.CurSelectCharacterID == CharacterInfo.characterID)
  else
    Widget:WBPSetSelect(false)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:UpdateMobileBtnState()
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.CurSelectCharacterID or self.CurSelectCharacterID <= 0 then
    return
  end
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[self.CurSelectCharacterID]
  if not self.TeamSystem.hasNextSlot and (not curCharacterID2Slot or curCharacterID2Slot.Slot <= 0) then
    return
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[self.CurSelectCharacterID]
  self.WidgetBP.WidgetSwitcher_Btn:SetActiveWidgetIndex(curCharacterID2Slot and curCharacterID2Slot.Slot > 0 and 0 or 1)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:BindEvent_Btn_Cancel_ButtonClickedEvent()
  if not self.CurSelectCharacterID then
    return
  end
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[self.CurSelectCharacterID]
  if curCharacterID2Slot then
    self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
    self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:BindEvent_Btn_Confirm_ButtonClickedEvent()
  if not self.CurSelectCharacterID then
    return
  end
  if not self.TeamSystem.hasNextSlot then
    return
  end
  self:PlayAnimation("RoleSelect")
  self.TeamSystem:InsertCharacterToWantedTeamInfo(self.TeamSystem.NextSlot, self.CurSelectCharacterID, true)
  self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:UpdateTeamIconList(bBlockUpdate)
  local teamInfos = self.TeamSystem.TeamInfos
  for slot = 1, 4 do
    local roleID = teamInfos[slot]
    local bIsPreview = false
    if self.TeamSystem.hasNextSlot and slot == self.TeamSystem.NextSlot and self.CurSelectCharacterID and self.CurSelectCharacterID > 0 then
      local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[self.CurSelectCharacterID]
      if not curCharacterID2Slot or curCharacterID2Slot.Slot <= 0 then
        roleID = self.CurSelectCharacterID
        bIsPreview = true
      end
    end
    local headItem = self.WidgetBP["RoleIcon_" .. slot]
    headItem.Img_Slc:SetVisibility(UE.ESlateVisibility.Collapsed)
    if roleID and 0 ~= roleID then
      headItem.Wgs_Add:SetActiveWidgetIndex(1)
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(roleID)
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(roleBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, headItem.Img_Avatar, "BaseTexture")
      end
    else
      headItem.Wgs_Add:SetActiveWidgetIndex(0)
    end
    headItem:WBPSetIconGray(bIsPreview)
  end
  self:UpdateStartBtnState()
  self:UpdateSelectedSlot()
  self:UpdateMobileBtnState()
  if not bBlockUpdate then
    self.ElementEntranceController:OnTeamDataChanged(teamInfos)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnHidden()
  c_UMG_WPUI_Entrance_RoleList_V2_Mobile.Super.OnHidden(self)
  self.CurSelectCharacterID = nil
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnClickTabEvent(DeleID, LuaIndex)
  if self.CurSubIndex == LuaIndex then
    return
  end
  c_UMG_WPUI_Entrance_RoleList_V2_Mobile.Super.OnClickTabEvent(self, DeleID, LuaIndex)
  if LuaIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Preview then
    self:OnSelectCharacter(nil)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnHoveredCharacterSlot(slotIndex)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnHoveredCharacterIcon(DelegateID, Index, CharacterID)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnUnhoveredCharacterSlot(slotIndex)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnUnhoveredCharacterIcon(DelegateID, Index, CharacterID)
end

function c_UMG_WPUI_Entrance_RoleList_V2_Mobile:OnClickedCharacterSlot(slotIndex)
  if not self.TeamSystem.TeamInfos then
    return
  end
  local CharacterID = self.TeamSystem.TeamInfos[slotIndex]
  if not CharacterID or CharacterID <= 0 then
    return
  end
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterID]
  if curCharacterID2Slot then
    self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
    if 1 == curCharacterID2Slot.Slot and self.CurSelectCharacterID and self.CurSelectCharacterID > 0 then
      self:UpdateCharacterDetail(self.CurSelectCharacterID)
    end
  end
end

return c_UMG_WPUI_Entrance_RoleList_V2_Mobile
