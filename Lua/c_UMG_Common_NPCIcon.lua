local c_UMG_Common_NPCIcon = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_NPCIcon:OnConstruct()
  self.WidgetSystem = nil
  self.LastPlayedAnimName = nil
  self.CurrentStateType = _SP.CommonEnumType.FunctionalNPCHeadIconShowType.None
  self.CurrentIconPath = ""
end

function c_UMG_Common_NPCIcon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    NavPointText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NavPoint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NavText_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RootScaleBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NavText_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local StyleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable)
  local SystemName = StyleTable[self.WidgetType].SystemName
  self.bDisableAllAnimation = false
  self.WidgetSystem = self.ParentSubModule:GetSubModuleSystem(SystemName)
  self.WidgetSystem:RegisterController(self.SceneWidgetComponentID, self)
  self.OnHeadIconShowTypeChanged_BindId = self.WidgetSystem.OnHeadIconShowTypeChanged:Register(self, self.SetHeadIconShowType)
  self.IconLoader = _SP.UIManager:CreateIconLoader("SceneWidgetManager")
  self:StateInitialize()
  self:UpdateNPCIcon()
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.UpdateNPCIcon, true)
end

function c_UMG_Common_NPCIcon:OnUnInitialize()
  if self.OnHeadIconShowTypeChanged_BindId then
    self.WidgetSystem.OnHeadIconShowTypeChanged:UnRegister(self.OnHeadIconShowTypeChanged_BindId)
    self.OnHeadIconShowTypeChanged_BindId = nil
  end
  if self.WidgetSystem then
    self.WidgetSystem:UnregisterController(self.SceneWidgetComponentID)
    self.WidgetSystem = nil
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_NPCIcon:OnShow()
end

function c_UMG_Common_NPCIcon:StateInitialize()
  self:SetWidgetLuaBindingValue("NavPoint_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("NavPointText_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("NavText_Title_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Common_NPCIcon:UpdateNPCIcon(bForceRefresh)
  if self.bNPCInfoTypeUpdated and not bForceRefresh then
    return
  end
  self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.IconAndTwoText
  if not self.WidgetSystem then
    return
  end
  local NPCHeadIconInfo = self.WidgetSystem:GetHeadIconInfo(self.SceneWidgetComponentID, bForceRefresh)
  if not NPCHeadIconInfo then
    _SP.Logger.LogWarn("c_UMG_Common_NPCIcon: GetHeadIconInfo() is nil")
    return
  end
  self.bNPCInfoTypeUpdated = true
  if NPCHeadIconInfo.IconType then
    if self.CurrentIconPath ~= NPCHeadIconInfo.IconPath then
      self.CurrentIconPath = NPCHeadIconInfo.IconPath
      self.IconLoader:LoadIcon(NPCHeadIconInfo.IconPath, self, self.OnLoadNPCIcon, self.WidgetBP, "NavPoint")
    end
    if NPCHeadIconInfo.IconNameID and NPCHeadIconInfo.IconFuncNameID then
      self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.IconAndTwoText
      local Text1 = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCHeadIconInfo.IconNameID))
      local Text2 = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCHeadIconInfo.IconFuncNameID))
      self.WidgetBP.NavPointText:SetText(Text1)
      self.WidgetBP.NavText_Title:SetText(Text2)
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif NPCHeadIconInfo.IconNameID or NPCHeadIconInfo.IconFuncNameID then
      self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.IconAndOneText
      local NPCName = NPCHeadIconInfo.IconNameID and NPCHeadIconInfo.IconNameID or NPCHeadIconInfo.IconFuncNameID
      local Text = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCName))
      self.WidgetBP.NavPointText:SetText(Text)
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.IconOnly
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.NavPoint:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    if NPCHeadIconInfo.IconNameID and NPCHeadIconInfo.IconFuncNameID then
      self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.TwoText
      local Text1 = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCHeadIconInfo.IconNameID))
      local Text2 = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCHeadIconInfo.IconFuncNameID))
      self.WidgetBP.NavPointText:SetText(Text1)
      self.WidgetBP.NavText_Title:SetText(Text2)
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif NPCHeadIconInfo.IconNameID or NPCHeadIconInfo.IconFuncNameID then
      self.InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType.OneText
      local NPCName = NPCHeadIconInfo.IconNameID and NPCHeadIconInfo.IconNameID or NPCHeadIconInfo.IconFuncNameID
      local Text = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(NPCName))
      self.WidgetBP.NavPointText:SetText(Text)
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.NavPointText:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.NavText_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.Logger.LogWarn("c_UMG_Common_NPCIcon: Table C_FunctionalNPCInfo IconNameID and IconFuncNameID are empty without Icon")
    end
    self.WidgetBP.NavPoint:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_NPCIcon:OnLoadNPCIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not self.WidgetBP or not IconObject then
    return
  end
  local ShowImage = ImgWidget and ImgWidget[ImgWidgetIconName]
  if nil == ShowImage then
    return
  end
  ShowImage:SetBrushFromTexture(IconObject, false)
end

function c_UMG_Common_NPCIcon:SetHeadIconShowType(IconShowTypeMap)
  local NewStateType = IconShowTypeMap[self.SceneWidgetComponentID]
  if nil ~= NewStateType and self.CurrentStateType ~= NewStateType then
    local InfoType = self.ParentSubModule.SubModuleConfig.NPCInfoType
    local EIconShowType = _SP.CommonEnumType.FunctionalNPCHeadIconShowType
    local AnimPlayParam = {}
    if NewStateType == EIconShowType.None then
      if self.InfoType == InfoType.IconAndTwoText or self.InfoType == InfoType.IconAndOneText then
        if self.CurrentStateType == EIconShowType.IconOnly or self.CurrentStateType == EIconShowType.IconAndName then
          AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
          AnimPlayParam.bReverse = true
        elseif self.CurrentStateType == EIconShowType.All then
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = true
        end
      elseif self.InfoType == InfoType.TwoText or self.InfoType == InfoType.OneText or self.InfoType == InfoType.IconOnly then
        if self.CurrentStateType == EIconShowType.All or self.CurrentStateType == EIconShowType.IconAndName then
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = true
        elseif self.CurrentStateType == EIconShowType.IconOnly then
          AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
          AnimPlayParam.bReverse = true
        end
      end
    elseif NewStateType == EIconShowType.IconOnly then
      if self.InfoType == InfoType.IconAndTwoText or self.InfoType == InfoType.IconAndOneText then
        if self.CurrentStateType == EIconShowType.None then
          AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
          AnimPlayParam.bReverse = false
        elseif self.CurrentStateType == EIconShowType.All then
          AnimPlayParam.Name = "Anim_NavigationNPC_Switch"
          AnimPlayParam.bReverse = true
        end
      elseif self.InfoType == InfoType.TwoText or self.InfoType == InfoType.OneText then
        if self.CurrentStateType == EIconShowType.All or self.CurrentStateType == EIconShowType.IconAndName then
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = true
        end
      elseif self.InfoType == InfoType.IconOnly and self.CurrentStateType == EIconShowType.None then
        AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
        AnimPlayParam.bReverse = false
      end
    elseif NewStateType == EIconShowType.IconAndName then
      if self.InfoType == InfoType.IconAndTwoText or self.InfoType == InfoType.IconAndOneText then
        if self.CurrentStateType == EIconShowType.None then
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = false
        elseif self.CurrentStateType == EIconShowType.IconOnly then
          AnimPlayParam.Name = "Anim_NavigationNPC_Switch"
          AnimPlayParam.bReverse = false
        end
      elseif self.InfoType == InfoType.TwoText or self.InfoType == InfoType.OneText then
        if self.CurrentStateType == EIconShowType.None or self.CurrentStateType == EIconShowType.IconOnly then
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = false
        end
      elseif self.InfoType == InfoType.IconOnly and self.CurrentStateType == EIconShowType.None then
        AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
        AnimPlayParam.bReverse = false
      end
    elseif NewStateType == EIconShowType.All then
      if self.InfoType == InfoType.IconAndTwoText or self.InfoType == InfoType.IconAndOneText then
        if self.CurrentStateType == EIconShowType.IconOnly then
          AnimPlayParam.Name = "Anim_NavigationNPC_Switch"
          AnimPlayParam.bReverse = false
        else
          AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
          AnimPlayParam.bReverse = false
        end
      elseif self.InfoType == InfoType.TwoText or self.InfoType == InfoType.OneText then
        AnimPlayParam.Name = "Anim_NavigationNPC_IconText_In"
        AnimPlayParam.bReverse = false
      elseif self.InfoType == InfoType.IconOnly then
        AnimPlayParam.Name = "Anim_NavigationNPC_Icon_In"
        AnimPlayParam.bReverse = false
      end
    end
    self.CurrentStateType = NewStateType
    if AnimPlayParam.Name then
      if self.LastPlayedAnimName then
        self:StopAnimation(self.LastPlayedAnimName)
        self.LastPlayedAnimName = nil
      end
      self.LastPlayedAnimName = AnimPlayParam.Name
      self:PlayAnimation(AnimPlayParam.Name, 0, 1, AnimPlayParam.bReverse and 1 or 0)
    end
  end
end

function c_UMG_Common_NPCIcon:SetRootWidgetVisible(bVisible)
  self:SetWidgetLuaBindingValue("RootScaleBox_Visibility", bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_Common_NPCIcon
