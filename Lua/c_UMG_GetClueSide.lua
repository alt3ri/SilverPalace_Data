local c_UMG_GetClueSide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local BoardByteTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardByteType

local function _FindClueBgImagePathByCaseType(styleRow)
  if not styleRow then
    return nil
  end
  return lt_CSM_CBN_CaseWidgetTable.GetStyleField(styleRow, "ClueBgImagePath")
end

local function _OnGetClueImageLoaded(owner, texture, caseType, widgetBP, comp)
  if not (texture and widgetBP and owner and owner.Info) or owner.Info.CaseType ~= caseType then
    return
  end
  local img = widgetBP[comp]
  if img and img.SetBrushFromTexture then
    img:SetBrushFromTexture(texture, false)
  end
end

local function _OnGetClueMaterialTextureLoaded(owner, texture, caseType, widgetBP, comp, paramName)
  if not (texture and widgetBP and owner and owner.Info) or owner.Info.CaseType ~= caseType then
    return
  end
  local img = widgetBP[comp]
  if not img or not img.GetDynamicMaterial then
    return
  end
  local material = img:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue(paramName, texture)
  end
end

local function _ApplyGetClueStyleByCaseType(self, caseType, styleRow)
  if not caseType or 0 == caseType or not self.WidgetBP then
    return
  end
  if not styleRow then
    return
  end
  local iconLoader = self.IconLoadBg
  if not iconLoader then
    return
  end
  local widgetBP = self.WidgetBP
  local rows = lt_CSM_CBN_CaseWidgetTable.GetMappingRowsForBoardUmgType(BoardUMGTypeEnum.GetClue)
  for i = 1, #rows do
    local mrow = rows[i]
    local fieldName = mrow.CaseWidgetTableName
    local comp = mrow.CaseWidgetUMGComponentName
    if type(fieldName) == "string" and "" ~= fieldName and type(comp) == "string" and "" ~= comp then
      local raw = lt_CSM_CBN_CaseWidgetTable.GetStyleField(styleRow, fieldName)
      if type(raw) == "string" and "" ~= raw then
        local bt = mrow.BoardByteType
        bt = type(bt) == "string" and tonumber(bt) or bt
        if bt == BoardByteTypeEnum.ImagePath then
          iconLoader:LoadIcon(raw, self, _OnGetClueImageLoaded, caseType, widgetBP, comp)
        elseif bt == BoardByteTypeEnum.MaterialParameter then
          local paramName = mrow.Parameter1
          if type(paramName) == "string" and "" ~= paramName then
            iconLoader:LoadIcon(raw, self, _OnGetClueMaterialTextureLoaded, caseType, widgetBP, comp, paramName)
          end
        end
      end
    end
  end
end

function c_UMG_GetClueSide:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CaseStaticText_Clue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClueName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Clue_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Case_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ClueBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ClueBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_CaseName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Root_Oly_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Root_Oly_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Root_Oly_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Icon_Segment_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Icon_Segment_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_Segment_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_Segment_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Icon_Segment_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Icon_Segment_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Case_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Case_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Case_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Case_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Case_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_WidgetRoot_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_WidgetRoot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_WidgetRoot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Switch_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Switch_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Switch_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Switch_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Switch_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueHover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueHover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueHover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueHover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueHover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_VX_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_VX_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_VX_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_VX_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_VX_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_VX_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_ClueBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_ClueBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_ClueBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_ClueBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Cule_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Cule_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Cule_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Cule_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Cule_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Cule_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CaseName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CaseName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CaseName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CaseName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CaseName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Deailt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Deailt_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deailt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Deailt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Deailt_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Deailt_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deailt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Deailt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Deailt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_Text_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_Text_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_InputPrompt_Text_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.Info = {}
  self:SetWidgetLuaBindingValue("Clue_Vis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("CaseStaticText_Clue", 1755100021)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1755100060)
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IconLoadBg = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_GetClueSide:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  if self.IconLoadBg then
    self.IconLoadBg:UnInitializeIconLoader()
    self.IconLoadBg = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_GetClueSide:OnShow()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetInfo(self.Info)
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_GetClueSide:OnHidden()
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_GetClueSide:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    if self.WidgetBP and self.WidgetBP.UMG_InputPrompt_Text and self.WidgetBP.UMG_InputPrompt_Text.UMG_InputPrompt then
      self.WidgetBP.UMG_InputPrompt_Text.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_Special_Left\"/>")
    end
  elseif self.WidgetBP and self.WidgetBP.UMG_InputPrompt_Text and self.WidgetBP.UMG_InputPrompt_Text.UMG_InputPrompt and self.WidgetBP.UMG_InputPrompt_Text.UMG_InputPrompt.Txt_Key then
    self.WidgetBP.UMG_InputPrompt_Text.UMG_InputPrompt.Txt_Key:SetText("<img id=\"H\"/>")
  end
end

function c_UMG_GetClueSide:OnLoadData(TipInfo)
  local ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  local CardData = ClueCfgMap[TipInfo.id]
  local Info = {}
  Info.ItemID = CardData.ID
  Info.Name = CardData.CardNameID
  self.Info = Info
  local PClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseClueTable, TipInfo.id)
  local CaseID = PClueCfg and PClueCfg.CaseID or 0
  local PCaseCfg = CaseID and 0 ~= CaseID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID) or nil
  local CaseType = PCaseCfg and PCaseCfg.CaseType or 0
  self.Info.CaseID = CaseID
  self.Info.CaseType = CaseType
  local styleRow = lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(CaseType)
  local ClueBgPath = _FindClueBgImagePathByCaseType(styleRow)
  if type(ClueBgPath) == "string" and "" ~= ClueBgPath and self.IconLoadBg then
    self:SetWidgetLuaBindingValue("Img_ClueBg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoadBg:LoadIcon(ClueBgPath, self, self.OnImageLoadedFinish_ClueBg)
  else
    self:SetWidgetLuaBindingValue("Img_ClueBg_Visibility", UE.ESlateVisibility.Collapsed)
  end
  _ApplyGetClueStyleByCaseType(self, CaseType, styleRow)
  local ImagePath = CardData.CardImagePath
  self.IconLoad:LoadIcon(ImagePath, self, self.OnImageLoadedFinish_ClueEvidence)
end

function c_UMG_GetClueSide:OnImageLoadedFinish_ClueBg(Image)
  if not Image then
    return
  end
  self:SetWidgetLuaBindingValue("Img_ClueBg_SetBrushFromTexture", Image)
end

function c_UMG_GetClueSide:OnImageLoadedFinish_ClueEvidence(Image)
  self.Info.Image = Image
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_GetClueSide:OnInterfaceDetail()
  self:BindEvent_Btn_ClickArea_OnClicked()
end

function c_UMG_GetClueSide:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View) then
    self:OnInterfaceDetail()
    return true
  end
  return false
end

function c_UMG_GetClueSide:SetInfo(Info)
  self.Info = Info
  if Info.Name then
    self:SetWidgetLuaBindingLocalizedText("ClueName", Info.Name)
  end
  if Info.Image and self.WidgetBP and self.WidgetBP.Image_Cule then
    self.WidgetBP.Image_Cule:SetBrushFromTexture(Info.Image)
  end
  self:SetWidgetLuaBindingValue("Clue_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GetClueSide:BindEvent_Btn_ClickArea_OnClicked()
  local CaseID = self.Info and self.Info.CaseID or 0
  local CaseType = self.Info and self.Info.CaseType or 0
  if 0 ~= CaseID and 0 ~= CaseType then
    _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "ClueBoard", {CaseID = CaseID, CaseType = CaseType}, false)
  else
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("CaseBoard")
  end
end

return c_UMG_GetClueSide
