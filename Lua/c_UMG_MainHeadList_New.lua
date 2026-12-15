local c_UMG_MainHeadList_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainHeadList_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HeadListItem04_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem01_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem01_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem02_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem02_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem03_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem03_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem04_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem04_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem02_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem03_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem04_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self:InitPlatformDiff()
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailModule then
    _SP.Logger.LogError("c_UMG_MainHeadList_New : PlayerDetailModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogError("c_UMG_MainHeadList_New : TeamDataSystem is nil")
    return
  else
    self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
  end
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if self.RoleManagerModule then
    self.CharacterOperatorSystem = self.RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.CharacterOperatorSystem.OnEventRoleChanged:Bind(self, self.OnChangeRoleCD)
      self.onRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogError("c_UMG_MainHeadList_New : CharacterOperatorSystem is nil")
    end
  end
  self.attributeSystem = self.ParentSubModule.SubSystems.AttributeSystem
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.attributeSystem.OnHpChange:Bind(self, self.OnHPChange)
  self.OnHPPercentChangedHandle = self.attributeSystem.OnHPPercentChanged:Register(self, self.OnHPPercentChanged)
  self.ParentSubModule.SubSystems.RoleWeapon.OnWeaponUltimateCD:Bind(self, self.OnWeaponUltimateCD)
  self.ParentSubModule.SubSystems.RoleWeapon.OnWeaponAdmisChange:Bind(self, self.UpdateAdmissionState)
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SwitchCharacter)
  if self.SystemHandle ~= nil then
    self.OnSwitchCharacterEnableHandle = self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnSwitchCharacterEnable)
    self.OnSwitchCharacterDisableHandle = self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnSwitchCharacterDisable)
  end
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if self.GameSettingSubModule then
    self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  else
    _SP.Logger.LogError("c_UMG_MainHeadList_New : GameSettingSubModule is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RoleList = {}
  self.Visible2TeamIndexMap = {}
  self.ElementTypeList = {}
  self.curRoleIndex = -1
  self.canAdmis = false
  self.BannedList = {}
  self:InitButtonsEvent()
end

function c_UMG_MainHeadList_New:InitPlatformDiff()
  for i = 1, 4 do
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      i,
      "_Button_HeadItem_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      i,
      "_Image_ShadowRole_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      i,
      "_Image_ShadowSkill_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      i,
      "_Image_ShadowBar_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      i,
      "_Image_ShadowInputPrompt_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_MainHeadList_New:InitButtonsEvent()
  for i = 1, 4 do
    self[table.concat({
      "BindEvent_HeadListItem0",
      i,
      "_Button_HeadItem_OnClicked"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_MainHeadList_New:BindEvent_HeadListItem0%s_Button_HeadItem_OnClicked!!!", i)
      self:OnClickedHeadItem(i)
    end
  end
end

function c_UMG_MainHeadList_New:OnClickedHeadItem(teamIndex)
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("c_UMG_MainHeadList_New : CharacterOperatorSystem is nil")
    return
  end
  local curRole = self.RoleList[teamIndex]
  if curRole then
    self.CharacterOperatorSystem:ChangeCharacterByShortcut(teamIndex)
  end
end

function c_UMG_MainHeadList_New:OnSwitchCharacterEnable()
  self:OnSwitchCharacterChanged(false)
end

function c_UMG_MainHeadList_New:OnSwitchCharacterDisable()
  self:OnSwitchCharacterChanged(true)
end

function c_UMG_MainHeadList_New:OnUnInitialize()
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.attributeSystem then
    self.attributeSystem.OnHpChange:UnBind()
    self.attributeSystem.OnHPPercentChanged:UnRegister(self.OnHPPercentChangedHandle)
  end
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.OnEventRoleChanged:UnBind()
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.onRoleChangedHandle)
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if nil ~= self.SystemHandle then
    self.SystemHandle:UnRegisterOnSystemFunctionEnable(self.OnSwitchCharacterEnableHandle)
    self.SystemHandle:UnRegisterOnSystemFunctionDisable(self.OnSwitchCharacterDisableHandle)
    self.SystemHandle = nil
    self.OnSwitchCharacterEnableHandle = nil
    self.OnSwitchCharacterDisableHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  _SP.Logger.Log("c_UMG_MainHeadList_New:bindid_EnterState bindid_LeaveState onRoleChanged  Test OnUnInitialize")
  self.ParentSubModule.SubSystems.RoleWeapon.OnWeaponUltimateCD:UnBind()
  self.ParentSubModule.SubSystems.RoleWeapon.OnWeaponAdmisChange:UnBind()
  if self.EntryInitializedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
    self.EntryInitializedBindID = nil
  end
  if self.EntryReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedBindID)
    self.EntryReleasedBindID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_MainHeadList_New:OnSwitchCharacterChanged(bDisable)
end

function c_UMG_MainHeadList_New:OnShow()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Fight then
    self.canAdmis = true
  end
  self:SetRoleTeamData()
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_New:OnHidden()
end

function c_UMG_MainHeadList_New:OnWeaponUltimateCD(curCD, maxCD, index, skipAnim)
  index = self.Visible2TeamIndexMap[index]
  if not index then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:OnWeaponUltimateCD Visible2TeamIndexMap wrong index %s", index)
    return
  end
  local curHeadItem = self.WidgetBP["HeadListItem0" .. index]
  if curHeadItem and 0 ~= maxCD then
    local percent = curCD / maxCD
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      index,
      "_ProgressBar_Skill_Percent"
    }), percent)
    if 1 == percent then
      local headItem = self.WidgetBP["HeadListItem0" .. index]
      if headItem then
        local elementType = 8
        headItem.Image_Icon:SetColorAndOpacity(headItem.ImgColor[elementType])
      end
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Light_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      if skipAnim then
      else
      end
    else
      local headItem = self.WidgetBP["HeadListItem0" .. index]
      if headItem then
        local elementType = self.ElementTypeList[index] or 8
        headItem.Image_Icon:SetColorAndOpacity(headItem.ImgColor[elementType])
      end
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Light_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainHeadList_New:UpdateAdmissionState(bcanAdmis, canAdmisList)
  if canAdmisList then
    self:UpdateAdmissionStateWantedPoster(bcanAdmis, canAdmisList)
  else
    self:UpdateAdmissionStateNormal(bcanAdmis)
  end
end

function c_UMG_MainHeadList_New:UpdateAdmissionStateNormal(bcanAdmis)
  for visibleIndex, teamIndex in ipairs(self.Visible2TeamIndexMap) do
    if bcanAdmis then
      if visibleIndex == self.CharacterOperatorSystem:GetCurRoleIndex() then
        if 1 == self:CountActiveRoleNum() then
          self:SetWidgetLuaBindingValue(table.concat({
            "HeadListItem0",
            teamIndex,
            "_Image_Change_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "HeadListItem0",
            teamIndex,
            "_Image_Change_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
      else
        self:SetWidgetLuaBindingValue(table.concat({
          "HeadListItem0",
          teamIndex,
          "_Image_Change_Visibility"
        }), UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        teamIndex,
        "_Image_Change_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainHeadList_New:UpdateAdmissionStateWantedPoster(bcanAdmis, canAdmisList)
  for visibleIndex, teamIndex in ipairs(self.Visible2TeamIndexMap) do
    if bcanAdmis and canAdmisList[visibleIndex] then
      if visibleIndex == self.CharacterOperatorSystem:GetCurRoleIndex() then
        if 1 == self:CountActiveRoleNum() then
          self:SetWidgetLuaBindingValue(table.concat({
            "HeadListItem0",
            teamIndex,
            "_Image_Change_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "HeadListItem0",
            teamIndex,
            "_Image_Change_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
      else
        self:SetWidgetLuaBindingValue(table.concat({
          "HeadListItem0",
          teamIndex,
          "_Image_Change_Visibility"
        }), UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        teamIndex,
        "_Image_Change_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainHeadList_New:ReflashAdmissionState()
  local canAdmis, canAdmisList = self.ParentSubModule.SubSystems.RoleWeapon:GetCurCanAdmis()
  self:UpdateAdmissionState(canAdmis, canAdmisList)
end

function c_UMG_MainHeadList_New:OnChangeRoleCD(time, maxTime)
  for visibleIndex, teamIndex in ipairs(self.Visible2TeamIndexMap) do
    if time > 0 then
      if visibleIndex ~= self.CharacterOperatorSystem:GetCurRoleIndex() then
        local newTime = tonumber(string.format("%.1f", time))
        self:SetWidgetLuaBindingValue(table.concat({
          "HeadListItem0",
          teamIndex,
          "_TextBlock_CD_Text"
        }), newTime)
        local curHeadItem = self.WidgetBP["HeadListItem0" .. teamIndex]
        if curHeadItem then
          local CDWidgetM = curHeadItem.Image_CD:GetDynamicMaterial()
          CDWidgetM:SetScalarParameterValue("Percent", time / maxTime)
        end
      else
        self:SetWidgetLuaBindingValue(table.concat({
          "HeadListItem0",
          teamIndex,
          "_TextBlock_CD_Text"
        }), "")
        local curHeadItem = self.WidgetBP["HeadListItem0" .. teamIndex]
        if curHeadItem then
          local CDWidgetM = curHeadItem.Image_CD:GetDynamicMaterial()
          CDWidgetM:SetScalarParameterValue("Percent", 0)
        end
      end
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        teamIndex,
        "_TextBlock_CD_Text"
      }), "")
      local curHeadItem = self.WidgetBP["HeadListItem0" .. teamIndex]
      if curHeadItem then
        local CDWidgetM = curHeadItem.Image_CD:GetDynamicMaterial()
        CDWidgetM:SetScalarParameterValue("Percent", 0)
      end
    end
  end
end

function c_UMG_MainHeadList_New:CheckHPIncreaseEvent()
  if not self.bIsShow then
    return
  end
  local inst_id_list = self.PlayerDetailModule:GetCurrentTeamInstIDList()
  if type(inst_id_list) ~= "table" then
    return
  end
  for index, inst_id in ipairs(inst_id_list) do
    local hp_percent_diff = self.attributeSystem:GetHPPercentDiff(inst_id)
    if nil ~= hp_percent_diff then
      local teamIndex = self.Visible2TeamIndexMap[index]
      if teamIndex then
        local headItem = self.WidgetBP["HeadListItem0" .. index]
        if headItem then
        end
      end
    end
  end
  self.attributeSystem:ClearHPPercentDiff()
end

function c_UMG_MainHeadList_New:OnHPChange(index, HP, MAXHP, LastHP)
  index = self.Visible2TeamIndexMap[index]
  if not index then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:OnHPChange Visible2TeamIndexMap wrong index %s", index)
    return
  end
  local hpPercent = HP / MAXHP
  local headItem = self.WidgetBP["HeadListItem0" .. index]
  if headItem then
    if HP < 1 then
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_ShadowSkill_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_ShadowInputPrompt_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      local headMaterial = headItem.Image_HeadIcon:GetDynamicMaterial()
      headMaterial:SetScalarParameterValue("Desaturation", 1)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Light_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_TextBlock_CD_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_CD_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Overlay_Change_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Skill_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Overlay_InputPrompt_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_ProgressBar_Health_Percent"
      }), 0)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_ShadowSkill_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_ShadowInputPrompt_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      local headMaterial = headItem.Image_HeadIcon:GetDynamicMaterial()
      headMaterial:SetScalarParameterValue("Desaturation", 0)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Light_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_TextBlock_CD_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_CD_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Overlay_Change_Visibility"
      }), self.canAdmis and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Skill_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Overlay_InputPrompt_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_ProgressBar_Health_Percent"
      }), hpPercent)
      if not LastHP or LastHP < HP then
      else
      end
    end
    if hpPercent <= 0.1 and HP >= 1 then
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_HealthBarRed_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_HealthBarRed_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        index,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainHeadList_New:OnHPPercentChanged()
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_New:ConcatUltimateIconPath(characterID)
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Ultimate01.icon_Skill_Munin_Ultimate01"
  end
  for k, v in pairs(SkillButtonIconTable) do
    if v.RoleID == characterID and 1 == v.IconID[3] then
      return table.concat({
        "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
        v.PathName,
        "/icon_Skill_",
        v.PathName,
        "_Ultimate0",
        tostring(v.IconID[3]),
        ".icon_Skill_",
        v.PathName,
        "_Ultimate0",
        tostring(v.IconID[3])
      })
    end
  end
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New:ConcatUltimateIconPath failed, pls check C_SkillButtonIconTable RoleID = %s", tostring(characterID))
  return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Ultimate01.icon_Skill_Munin_Ultimate01"
end

function c_UMG_MainHeadList_New:SetUltimateBtnColor(headItem, teamIndex)
  local elementType = self.ElementTypeList[teamIndex] or 8
  headItem.Image_Light:SetColorAndOpacity(headItem.ImgColor[elementType])
  headItem.Image_IconOutline:SetColorAndOpacity(headItem.ImgColor[elementType])
  headItem.Image_Icon:SetColorAndOpacity(headItem.ImgColor[elementType])
  self:SetWidgetLuaBindingValue(table.concat({
    "HeadListItem0",
    teamIndex,
    "_ProgressBar_Skill_FillColorAndOpacity"
  }), headItem.ImgColor[elementType])
end

function c_UMG_MainHeadList_New:InitRoleListAndMap()
  local currentTeamList = self.PlayerDetailModule:GetCurrentTeamList()
  if not currentTeamList or 0 == _SP.SPUtil.CountTableNum(currentTeamList) then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:SetRoleTeamData currentTeamList is nil")
    return
  end
  self.RoleList = {}
  self.Visible2TeamIndexMap = {}
  local VisibleIndex = 0
  for k, v in pairs(currentTeamList) do
    if v and 0 ~= v then
      VisibleIndex = VisibleIndex + 1
      self.RoleList[k] = {roleID = v, visibleIndex = VisibleIndex}
      self.Visible2TeamIndexMap[VisibleIndex] = k
    else
      self.RoleList[k] = {roleID = 0, visibleIndex = nil}
    end
  end
end

function c_UMG_MainHeadList_New:SetRoleTeamData()
  self:InitRoleListAndMap()
  for i = 1, 4 do
    local curRole = self.RoleList[i]
    if curRole and 0 ~= curRole.roleID and not self.BannedList[i] then
      self:SetRoleState(i, curRole.roleID, curRole.visibleIndex)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        i,
        "_WidgetSwitcher_Head_ActiveWidgetIndex"
      }), 1)
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        i,
        "_Image_ShadowSkill_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
  self:OnRoleChanged(self.CharacterOperatorSystem:GetCurRoleIndex())
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_New:SetRoleState(teamIndex, roleID, visibleIndex)
  local curWidget = self.WidgetBP["HeadListItem0" .. teamIndex]
  if not curWidget then
    return
  end
  self:SetWidgetLuaBindingValue(table.concat({
    "HeadListItem0",
    teamIndex,
    "_WidgetSwitcher_Head_ActiveWidgetIndex"
  }), 0)
  self:SetWidgetLuaBindingValue(table.concat({
    "HeadListItem0",
    teamIndex,
    "_TextBlock_CD_Text"
  }), "")
  local CDWidgetM = curWidget.Image_CD:GetDynamicMaterial()
  CDWidgetM:SetScalarParameterValue("Percent", 0)
  local headIconName = self.PlayerDetailModule:GetCharacterHeadIcon(roleID)
  local roleBaseInfo = self.PlayerDetailModule:GetCharacterData(roleID)
  if not roleBaseInfo then
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      teamIndex,
      "_WidgetSwitcher_Head_ActiveWidgetIndex"
    }), 1)
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      teamIndex,
      "_Image_ShadowSkill_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:SetRoleState PlayerDetailModule:GetCharacterData nil roleID = %s", roleID)
    return
  end
  self:LoadIcon(headIconName, self, self.OnLoadMaterialIcon, curWidget.Image_HeadIcon, "BaseTexture")
  local ultimateIconPath = self:ConcatUltimateIconPath(roleBaseInfo.character_id)
  if ultimateIconPath then
    self.IconLoader:LoadIcon(ultimateIconPath, self, self.OnLoadIcon, curWidget.Image_Icon)
  end
  local elementType = roleBaseInfo.Element_Type
  if nil ~= elementType then
    self.ElementTypeList[teamIndex] = elementType
    self:SetUltimateBtnColor(curWidget, teamIndex)
  else
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:SetRoleState elementType is nil, roleID %d", roleID)
  end
  if self.GameSettingSubModule then
    curWidget.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ChangeRole" .. teamIndex)))
  else
    curWidget.UMG_InputPrompt:NativeSetText("")
  end
  if 1 == teamIndex then
    self.curRoleIndex = teamIndex
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      teamIndex,
      "_Select_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      teamIndex,
      "_Select_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
  if roleBaseInfo:IsTempData() then
    local tmpTransID = roleBaseInfo:GetTempDataTag()
    if tmpTransID then
      curWidget.UMG_CornerTag_Common.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tmpTransID))
      curWidget.UMG_CornerTag_Common:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      curWidget.UMG_CornerTag_Common:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    curWidget.UMG_CornerTag_Common:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(visibleIndex - 1)
  if bHas then
    self:OnHPChange(visibleIndex, curHealth, maxHealth, nil)
  end
  local bHasUltimate, OutMaxValue, OutCurrentValue = CharacterInfo:GetUltimateAmmoDepotByCharacterID(roleID)
  if bHasUltimate then
    self:OnWeaponUltimateCD(OutCurrentValue, OutMaxValue, visibleIndex, true)
  end
end

function c_UMG_MainHeadList_New:OnRoleChanged(index)
  if self.curRoleIndex == index then
    return
  end
  local headItem = self.WidgetBP["HeadListItem0" .. self.curRoleIndex]
  if headItem then
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      self.curRoleIndex,
      "_Select_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
  local curHeadItem = self.WidgetBP["HeadListItem0" .. self.curRoleIndex]
  if curHeadItem then
    self:SetWidgetLuaBindingValue(table.concat({
      "HeadListItem0",
      index,
      "_Select_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:ReflashAdmissionState()
  self.curRoleIndex = index
end

function c_UMG_MainHeadList_New:CountActiveRoleNum()
  local ActiveRoleNum = 0
  local Len = #self.RoleList
  for i = 1, Len do
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(i - 1)
    if bHas and curHealth and curHealth >= 1 then
      ActiveRoleNum = ActiveRoleNum + 1
    end
  end
  return ActiveRoleNum
end

function c_UMG_MainHeadList_New:OnActiveTeamChange()
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function c_UMG_MainHeadList_New:OnLeaveWorldState(fromState, toState)
end

function c_UMG_MainHeadList_New:ShowByWorldState(WorldState)
  local showtbl = {
    [UE.EWorldState.EWS_Normal] = 1
  }
  if 1 == showtbl[WorldState] then
  end
  local showAdmission = {
    [UE.EWorldState.EWS_Fight] = 1,
    [UE.EWorldState.EWS_PostFight] = 1
  }
  if 1 == showAdmission[WorldState] then
    self.canAdmis = true
    for i = 1, 4 do
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        i,
        "_Overlay_Change_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self.canAdmis = false
    for i = 1, 4 do
      self:SetWidgetLuaBindingValue(table.concat({
        "HeadListItem0",
        i,
        "_Overlay_Change_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
  _SP.Logger.Log("c_UMG_MainHeadList_New:bindid_EnterState bindid_LeaveState  self.WidgetBP.UniFallView_HeadList  Test OnUse")
end

function c_UMG_MainHeadList_New:RefreshBindKeyState()
  if not self.GameSettingSubModule then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 3 == DeviceType then
  else
    for i = 1, 4 do
      local curWidget = self.WidgetBP["HeadListItem0" .. i]
      if curWidget then
        curWidget.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ChangeRole" .. i)))
      end
    end
  end
  self.DeviceType = DeviceType
end

function c_UMG_MainHeadList_New:ShowHeadListByBannedList(BannedList)
  self.BannedList = BannedList or {}
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_MainHeadList_New:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_MainHeadList_New:MatchKeyImg(keyName)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

return c_UMG_MainHeadList_New
