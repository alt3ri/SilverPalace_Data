local It_CSM_PUI_WPHH_HilbertAvatarSlot = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_WPHH_HilbertAvatarSlot:OnConstruct_Extend()
  local WantedPosterID = 0
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    WantedPosterID = WantedPosterGameplayModule:GetWPEntryID() or 0
  end
  self.HeroList = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.HeroList = self.PlayerDetailDataModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, WantedPosterID) or {}
  end
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:OnDestruct_Extend()
  if self.MainHeadController then
    self.MainHeadController:OnDestroy()
    self.MainHeadController = nil
  end
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:SetHeroIndex(InIndex, bInRouge, ParentController)
  self.HeroIndex = InIndex or 1
  self.bInRouge = bInRouge
  self.ParentController = ParentController
  self:SetSlotTypeStatic()
  self:UpdataHeroDisplay()
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:TryGetRewardGemByIndex(Index, IsCanRemove)
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:ClearRewardGem()
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:SetSlotTypeStatic()
  if self.WidgetBP.Overlay_Main then
    self.WidgetBP.Overlay_Main:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Panel_Cost then
    self.WidgetBP.Panel_Cost:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Panel_Dot then
    self.WidgetBP.Panel_Dot:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 1 == self.HeroIndex and self.bInRouge then
    if self.MainHeadController then
      self.MainHeadController:OnDestroy()
      self.MainHeadController = nil
    end
    self.MainHeadController = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Battle/lt_Common_MainHead").New(self.ParentController, self.WidgetBP, 1)
    if self.MainHeadController then
      self.MainHeadController:SetRoleID(self.HeroList[self.HeroIndex], 1, false)
      self.MainHeadController:HideInputKey()
    end
  end
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:UpdataHeroDisplay()
  if not self.HeroList[self.HeroIndex] then
    return
  end
  if 0 == self.HeroList[self.HeroIndex] then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterTeamHeadIcon(self.HeroList[self.HeroIndex])
    self:LoadIcon(HeadIconPath, self, self.LoadHeroMaterialIcon)
    local CharacterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, self.HeroList[self.HeroIndex])
    if CharacterData and self.WidgetBP.WidgetSwitcher_Quality then
      local Quality = 0
      if CharacterData.Rare_Type ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
        Quality = 1
      end
      if self.WidgetBP.WidgetSwitcher_Quality then
        self.WidgetBP.WidgetSwitcher_Quality:SetActiveWidgetIndex(Quality)
      end
    end
    if self.WidgetBP.UMG_InputPrompt then
      self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.CP_Skill then
      self.WidgetBP.CP_Skill:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function It_CSM_PUI_WPHH_HilbertAvatarSlot:LoadHeroMaterialIcon(Texture)
  if self.WidgetBP.Img_Head and self.WidgetBP.Img_Head:GetDynamicMaterial() then
    local headImageM = self.WidgetBP.Img_Head:GetDynamicMaterial()
    headImageM:SetTextureParameterValue("BaseTexture", Texture)
  elseif self.WidgetBP.Image_HeadIcon and self.WidgetBP.Image_HeadIcon:GetDynamicMaterial() then
    local headIconM = self.WidgetBP.Image_HeadIcon:GetDynamicMaterial()
    headIconM:SetTextureParameterValue("BaseTexture", Texture)
  end
end

return It_CSM_PUI_WPHH_HilbertAvatarSlot
