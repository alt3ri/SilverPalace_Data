local c_UMG_MidUpPop_POI = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")
local DyeWidgetNameList = {
  "Image_Shadow_Icon",
  "Image_Shadow_Text",
  "Txt_Event"
}

function c_UMG_MidUpPop_POI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    POI_Txt_Event = _SP.CommonDefine.WidgetLuaBindingType.FText,
    POI_Txt_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Shadow_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Shadow_Text_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Event_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  self.ETaskState = {
    Start = 0,
    Success = 1,
    Failed = 2
  }
  self.CurTaskState = self.ETaskState.Start
  if self.WidgetBP.Image_Icon then
    self.DynamicMaterial_Image_Icon = self.WidgetBP.Image_Icon:GetDynamicMaterial()
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_MidUpPop_POI:OnUnInitialize()
  self.IconLoader:UnInitializeIconLoader()
end

function c_UMG_MidUpPop_POI:InitData(showData)
  local POITaskId, TaskState = tonumber(showData[1]), tonumber(showData[2])
  _SP.Logger.Log("  c_UMG_MidUpPop_POI:InitData ")
  local C_TaskTaskUITablePOI_Info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, POITaskId)
  if not C_TaskTaskUITablePOI_Info then
    _SP.Logger.LogCfgError("C_TaskTaskUITable_POI", POITaskId, nil, "c_UMG_MidUpPop_POI:InitData  Get  Table:C_TaskTaskUITable_POI  ID:%d  Failed", POITaskId)
    return
  end
  self:SetWidgetLuaBindingLocalizedText("POI_Txt_Title", C_TaskTaskUITablePOI_Info.task_name)
  self.CurTaskState = TaskState
  if self.CurTaskState == self.ETaskState.Start then
    self:SetWidgetLuaBindingLocalizedText("POI_Txt_Event", C_TaskTaskUITablePOI_Info.task_typeid)
  elseif self.CurTaskState == self.ETaskState.Success then
    self:SetWidgetLuaBindingLocalizedText("POI_Txt_Event", 1820100013)
  elseif self.CurTaskState == self.ETaskState.Failed then
    self:SetWidgetLuaBindingLocalizedText("POI_Txt_Event", 1000012193)
  end
  local TaskPopupType = C_TaskTaskUITablePOI_Info.TaskPopupType or _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Normal
  local IconPath = self:_GetPOIIconPath(TaskPopupType)
  if IconPath and "" ~= IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedIcon)
  end
  for _, DyeWidgetName in pairs(DyeWidgetNameList) do
    self:UpdateColor(DyeWidgetName)
  end
end

function c_UMG_MidUpPop_POI:_GetPOIIconPath(TaskPopupType)
  if not self._POIIconPathMap then
    self._POIIconPathMap = {}
    local PopupTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_POITaskPopupTypeUITable)
    if PopupTypeTable then
      for ID, RowData in pairs(PopupTypeTable) do
        local PopupType = RowData.POITaskPopupType
        if PopupType then
          if self._POIIconPathMap[PopupType] then
            _SP.Logger.LogWarn("c_UMG_MidUpPop_POI:_GetPOIIconPath  C_POITaskPopupTypeUITable  Duplicate POITaskPopupType:%s  ID:%s", tostring(PopupType), tostring(ID))
          else
            self._POIIconPathMap[PopupType] = RowData.IconPath
          end
        end
      end
    else
      _SP.Logger.LogWarn("c_UMG_MidUpPop_POI:_GetPOIIconPath  Get  Table:C_POITaskPopupTypeUITable  Failed")
    end
  end
  local IconPath = self._POIIconPathMap[TaskPopupType]
  if not IconPath or "" == IconPath then
    IconPath = self.ParentSubModule.SubModuleConfig.POIDefaultIconPath
  end
  return IconPath
end

function c_UMG_MidUpPop_POI:UpdateColor(DyeWidgetName)
  if type(DyeWidgetName) ~= "string" then
    return
  end
  local ColorList = self.WidgetBP[DyeWidgetName .. "_Color"]
  if not ColorList then
    _SP.Logger.LogWarn("  c_UMG_MidUpPop_POI:UpdateColor  WidgetBP  DyeWidgetName:%s  Not Find", tostring(DyeWidgetName))
    return
  end
  ColorList = ColorList:ToTable()
  if not ColorList then
    _SP.Logger.LogWarn("  c_UMG_MidUpPop_POI:UpdateColor  WidgetBP  DyeWidgetName:%s  ToTable  Failed", tostring(DyeWidgetName))
    return
  end
  local ColorIndex = 1
  if self.CurTaskState == self.ETaskState.Failed then
    ColorIndex = 2
  end
  self:SetWidgetLuaBindingValue(DyeWidgetName .. "_ColorAndOpacity", ColorList[ColorIndex])
end

function c_UMG_MidUpPop_POI:OnShow()
  _SP.Logger.Log("  c_UMG_MidUpPop_POI:OnShow")
  self:StopAllUserWidgetAnimationEvent()
  self:PlayAnimation_ReceiveEndByTimer("Anim_In")
  self.CurrentAnimationName = "Anim_In"
  self.AnimationPlaying = true
end

function c_UMG_MidUpPop_POI:Anim_In_OnAnimationEnd()
  _SP.Logger.Log("  c_UMG_MidUpPop_POI:Anim_In_OnAnimationEnd")
  self:PlayAnimation_ReceiveEndByTimer("Anim_Out")
  self.CurrentAnimationName = "Anim_Out"
end

function c_UMG_MidUpPop_POI:Anim_Out_OnAnimationEnd()
  _SP.Logger.Log("  c_UMG_MidUpPop_POI:Anim_Out_OnAnimationEnd")
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_MidUpPop_POI:OnHidden()
  _SP.Logger.Log("  c_UMG_MidUpPop_POI:OnHidden")
end

function c_UMG_MidUpPop_POI:OnLoadedIcon(Texture)
  if not Texture or not self.DynamicMaterial_Image_Icon then
    return
  end
  self.DynamicMaterial_Image_Icon:SetTextureParameterValue("BaseColorTexture", Texture)
end

return c_UMG_MidUpPop_POI
