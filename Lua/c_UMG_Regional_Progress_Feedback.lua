local c_UMG_Regional_Progress_Feedback = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MAX_TIER_WIDGETS = 4
local PLACEHOLDER_TRANS_ID = 1010500313
local bUsePopupAnimation = true
local NO_ANIM_DISPLAY_SECONDS = 3

local function ParseFeedbackShowData(showData)
  if not showData then
    return nil, nil, nil
  end
  local subregionID = showData.SubregionID or showData.SubRegionID or showData[1]
  local rewardValue = showData.RewardValue or showData[2]
  local claimed = showData.Claimed or showData[3] or {}
  return subregionID, rewardValue, claimed
end

local function GetSubRegionThresholds(subregionID)
  local thresholds = {}
  if not subregionID then
    return thresholds
  end
  local subRegionReward = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable, subregionID)
  if not subRegionReward or not subRegionReward.Reward then
    return thresholds
  end
  for _, rewardID in ipairs(subRegionReward.Reward) do
    local rewardData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardDataTable, rewardID)
    if rewardData and rewardData.PrograssValue then
      thresholds[#thresholds + 1] = rewardData.PrograssValue
    end
  end
  return thresholds
end

local function GetDuctRowMap()
  local ductMap = {}
  local ductCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DuctUI)
  if not ductCfg then
    return ductMap
  end
  for _, row in pairs(ductCfg) do
    if row.RewardID then
      ductMap[row.RewardID] = row
    end
  end
  return ductMap
end

local function GetCompletedTierIndex(thresholds, rewardValue)
  local completedIndex = 0
  for i, tier in ipairs(thresholds) do
    if rewardValue and tier <= rewardValue then
      completedIndex = i
    end
  end
  return completedIndex
end

local function GetProgressRewardDescID(subregionID, rewardValue)
  if not subregionID or not rewardValue then
    return 0
  end
  local subRegionReward = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable, subregionID)
  if not subRegionReward or not subRegionReward.Reward then
    return 0
  end
  for _, rewardID in pairs(subRegionReward.Reward) do
    local rewardData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardDataTable, rewardID)
    if rewardData and rewardData.PrograssValue == rewardValue then
      return rewardData.PrograssName or 0
    end
  end
  return 0
end

local function GetItemBindingPrefix(itemIndex)
  return "UMG_Regional_Progress_Item_" .. tostring(itemIndex)
end

function c_UMG_Regional_Progress_Feedback:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Exploration_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Exploration_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Exploration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Exploration_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Exploration_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Exploration_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Tilte_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tilte_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Tilte_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tilte_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tilte_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tilte_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Tilte_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Decoration_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Decoration_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Decoration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Decoration_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Decoration_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Decoration_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Max_Effect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Max_Effect_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Max_Effect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Max_Effect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Max_Effect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Max_Effect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slider_Particle_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Particle_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Particle_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Particle_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Particle_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Particle_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Particle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Particle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Particle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slider_Particle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slider_Glow_1_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Glow_1_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Glow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Glow_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slider_Glow_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slider_Glow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Glow_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slider_Glow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Progress_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Progress_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Progress_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Progress_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Progress_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Progress_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Sw_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Sw_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Sw_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Sw_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Regional_Progress_Item_0_Img_Activate_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Activate_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_CanvasPanel_TreasureChes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_CanvasPanel_TreasureChes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_CanvasPanel_TreasureChes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_CanvasPanel_TreasureChes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Decorative_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Decorative_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Decorative_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Decorative_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Decorative_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Decorative_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Decorative_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Decorative_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_TreasureChest_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Activate_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Activate_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Activate_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Activate_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Activate_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Activate_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Unlock_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Unlock_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Unlock_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Unlock_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Unlock_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Grey_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Grey_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Grey_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Grey_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Grey_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Img_Activate_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_0_Img_Activate_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_0_Img_Activate_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Img_Activate_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Img_Activate_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Img_Activate_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Regional_Progress_Item_0_Text_Num_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Regional_Progress_Item_0_Text_Num_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Text_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_Text_Num_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_Text_Num_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_Text_Num_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_0_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_0_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_0_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Sw_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Sw_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Sw_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Sw_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Regional_Progress_Item_1_Img_Activate_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Activate_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_CanvasPanel_TreasureChes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_CanvasPanel_TreasureChes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_CanvasPanel_TreasureChes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_CanvasPanel_TreasureChes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Decorative_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Decorative_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Decorative_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Decorative_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Decorative_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Decorative_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Decorative_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Decorative_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_TreasureChest_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Activate_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Activate_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Activate_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Activate_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Activate_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Activate_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Unlock_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Unlock_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Unlock_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Unlock_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Unlock_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Grey_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Grey_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Grey_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Grey_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Grey_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Img_Activate_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_1_Img_Activate_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_1_Img_Activate_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Img_Activate_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Img_Activate_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Img_Activate_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Regional_Progress_Item_1_Text_Num_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Regional_Progress_Item_1_Text_Num_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Text_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_Text_Num_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_Text_Num_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_Text_Num_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Sw_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Sw_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Sw_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Sw_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Regional_Progress_Item_2_Img_Activate_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Activate_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_CanvasPanel_TreasureChes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_CanvasPanel_TreasureChes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_CanvasPanel_TreasureChes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_CanvasPanel_TreasureChes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Decorative_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Decorative_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Decorative_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Decorative_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Decorative_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Decorative_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Decorative_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Decorative_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_TreasureChest_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Activate_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Activate_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Activate_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Activate_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Activate_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Activate_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Unlock_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Unlock_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Unlock_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Unlock_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Unlock_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Grey_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Grey_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Grey_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Grey_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Grey_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Img_Activate_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_2_Img_Activate_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_2_Img_Activate_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Img_Activate_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Img_Activate_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Img_Activate_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Regional_Progress_Item_2_Text_Num_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Regional_Progress_Item_2_Text_Num_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Text_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_Text_Num_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_Text_Num_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_Text_Num_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Sw_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Sw_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Sw_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Sw_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Regional_Progress_Item_3_Img_Activate_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Activate_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_CanvasPanel_TreasureChes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_CanvasPanel_TreasureChes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_CanvasPanel_TreasureChes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_CanvasPanel_TreasureChes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Decorative_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Decorative_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Decorative_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Decorative_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Decorative_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Decorative_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Decorative_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Decorative_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_TreasureChest_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Activate_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Activate_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Activate_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Activate_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Activate_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Activate_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Unlock_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Unlock_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Unlock_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Unlock_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Unlock_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Grey_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Grey_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Grey_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Grey_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Grey_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Img_Activate_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Regional_Progress_Item_3_Img_Activate_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Regional_Progress_Item_3_Img_Activate_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Img_Activate_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Img_Activate_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Img_Activate_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Regional_Progress_Item_3_Text_Num_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Regional_Progress_Item_3_Text_Num_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Text_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_Text_Num_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_Text_Num_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_Text_Num_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Regional_Progress_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Regional_Progress_Item_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Regional_Progress_Item_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Regional_Progress_Item_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.UMG_Regional_Progress_Item = {
    self.WidgetBP.UMG_Regional_Progress_Item_0,
    self.WidgetBP.UMG_Regional_Progress_Item_1,
    self.WidgetBP.UMG_Regional_Progress_Item_2,
    self.WidgetBP.UMG_Regional_Progress_Item_3
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TargetPercent = nil
  self.SourcePercent = nil
  self.TargetWidget = nil
  self.bTargetIsDuct = false
  self.dynMat = nil
  self.bUpdatePercent = false
  self.TotalTime = 1.5
  self.CurrentTime = 0
end

function c_UMG_Regional_Progress_Feedback:OnUnInitialize()
  self.TargetWidget = nil
  self.dynMat = nil
  self:ClearAutoCloseTimer()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Regional_Progress_Feedback:ClearAutoCloseTimer()
  if self.AutoCloseTimerHandle then
    local viewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule:GetViewModel()
    if viewModel then
      viewModel:ClearTimer(self.AutoCloseTimerHandle)
    end
    self.AutoCloseTimerHandle = nil
  end
end

function c_UMG_Regional_Progress_Feedback:ClosePopup()
  self:ClearAutoCloseTimer()
  if self.ParentSubModule and self.ParentSubModule.RemoveCurPopUp then
    self.ParentSubModule:RemoveCurPopUp()
  end
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_Regional_Progress_Feedback:ScheduleAutoClose()
  self:ClearAutoCloseTimer()
  local viewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule:GetViewModel()
  if not viewModel then
    self:ClosePopup()
    return
  end
  self.AutoCloseTimerHandle = viewModel:StartTimer_Callback(NO_ANIM_DISPLAY_SECONDS, self, self.OnAutoCloseTimer)
end

function c_UMG_Regional_Progress_Feedback:OnAutoCloseTimer()
  self.AutoCloseTimerHandle = nil
  self:ClosePopup()
end

function c_UMG_Regional_Progress_Feedback:PauseAnimation()
  if bUsePopupAnimation and self.AnimationPlaying and self.CurrentAnimationName then
    self:PauseAnimationEvent(self.CurrentAnimationName)
  end
  self:ClearAutoCloseTimer()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Regional_Progress_Feedback:ResumeAnimation()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if bUsePopupAnimation then
    if self.AnimationPlaying and self.CurrentAnimationName then
      self:ResumeAnimationEvent(self.CurrentAnimationName)
    end
  else
    self:ScheduleAutoClose()
  end
end

function c_UMG_Regional_Progress_Feedback:OnShow()
  if bUsePopupAnimation then
    self:StopAllUserWidgetAnimationEvent()
    self:PlayAnimation_ReceiveEndByTimer("Common_In")
    self.CurrentAnimationName = "Common_In"
    self.AnimationPlaying = true
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  else
    self.AnimationPlaying = false
    self.CurrentAnimationName = false
    self:ScheduleAutoClose()
  end
end

function c_UMG_Regional_Progress_Feedback:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Regional_Progress_Feedback:OnCoreTick(DeltaTime)
  if self.bUpdatePercent then
    self.CurrentTime = self.CurrentTime + DeltaTime
    local Percent = self.CurrentTime / self.TotalTime
    Percent = Percent / 4 + self.SourcePercent
    self:UpdateBarProcess(Percent > 1 and 1 or Percent)
    if Percent > self.TargetPercent then
      self.bUpdatePercent = false
      self:SetWidgetLuaBindingValue(self.TextNumColorWidgetStr, self.WidgetBP.Text_Color[2])
      local args = {
        WidgetBP = self.TargetWidget,
        bIsReusable = true,
        LuaObject = self
      }
      if self.bTargetIsDuct then
        self.TargetWidget.Sw_State:SetActiveWidgetIndex(2)
        args.AnimationName = "Unlock_In"
        args.Callback = self.Unlock_In_OnAnimationEnd
      else
        self.TargetWidget.Sw_State:SetActiveWidgetIndex(1)
        args.AnimationName = "Activate_In"
        args.Callback = self.Activate_In_OnAnimationEnd
      end
      self:PlayUserWidgetAnimation(args)
    end
  end
end

function c_UMG_Regional_Progress_Feedback:InitData(showData)
  local subregionID, rewardValue, claimed = ParseFeedbackShowData(showData)
  if not subregionID or not rewardValue then
    _SP.Logger.LogWarn("c_UMG_Regional_Progress_Feedback:InitData invalid showData")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[RegionalProgressFeedback] SubregionID=%s RewardValue=%s Claimed=%s", tostring(subregionID), tostring(rewardValue), tostring(claimed))
  local subRegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, subregionID)
  if subRegionCfg and subRegionCfg.NameID then
    self:SetWidgetLuaBindingLocalizedText("Text_Tilte_Text", subRegionCfg.NameID)
  else
    _SP.Logger.LogCfgError("C_SubRegionData", subregionID, nil, "c_UMG_Regional_Progress_Feedback:InitData C_SubRegionData nil, id=%s", tostring(subregionID))
    self:SetWidgetLuaBindingValue("Text_Tilte_Text", "")
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", 1820100025)
  local thresholds = GetSubRegionThresholds(subregionID)
  local completedIndex = GetCompletedTierIndex(thresholds, rewardValue)
  completedIndex = completedIndex > 0 and completedIndex or 1
  local tierCount = #thresholds
  self.TargetWidget = self.UMG_Regional_Progress_Item[completedIndex]
  local ductMap = GetDuctRowMap()
  self.bTargetIsDuct = nil ~= thresholds[completedIndex] and nil ~= ductMap[thresholds[completedIndex]]
  local TextColor = self.WidgetBP.Text_Color
  self.TextNumColorWidgetStr = "UMG_Regional_Progress_Item_3_Text_Num_ColorAndOpacity"
  for itemIndex = 0, MAX_TIER_WIDGETS - 1 do
    local tierIndex = itemIndex + 1
    local prefix = GetItemBindingPrefix(itemIndex)
    local ductRow = thresholds[tierIndex] and ductMap[thresholds[tierIndex]]
    if tierCount < tierIndex then
      self:SetWidgetLuaBindingValue(prefix .. "_Visibility", UE.ESlateVisibility.Collapsed)
    elseif ductRow then
      self:SetWidgetLuaBindingValue(prefix .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if tierIndex <= completedIndex - 1 then
        self:SetWidgetLuaBindingValue(prefix .. "_Sw_State_ActiveWidgetIndex", 2)
        self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_ColorAndOpacity", TextColor[2])
      else
        if tierIndex == completedIndex then
          self.TextNumColorWidgetStr = prefix .. "_Text_Num_ColorAndOpacity"
        end
        self:SetWidgetLuaBindingValue(prefix .. "_Sw_State_ActiveWidgetIndex", 0)
        self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_ColorAndOpacity", TextColor[1])
      end
      self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_Text", thresholds[tierIndex])
      self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue(prefix .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if tierIndex <= completedIndex - 1 then
        self:SetWidgetLuaBindingValue(prefix .. "_Sw_State_ActiveWidgetIndex", 1)
        self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_ColorAndOpacity", TextColor[2])
        local isClaimed = false
        for _, v in ipairs(claimed) do
          if v == thresholds[tierIndex] then
            self:SetWidgetLuaBindingValue(prefix .. "_Img_TreasureChest_Icon_Visibility", UE.ESlateVisibility.Collapsed)
            self:SetWidgetLuaBindingValue(prefix .. "_Img_Decorative_1_Visibility", UE.ESlateVisibility.Collapsed)
            self:SetWidgetLuaBindingValue(prefix .. "_Img_Decorative_2_Visibility", UE.ESlateVisibility.Collapsed)
            self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_ColorAndOpacity", TextColor[3])
            isClaimed = true
            break
          end
        end
        if not isClaimed then
          local ActivateInAnimation = self.UMG_Regional_Progress_Item[tierIndex] and self.UMG_Regional_Progress_Item[tierIndex].Activate_In
          if ActivateInAnimation then
            self.UMG_Regional_Progress_Item[tierIndex]:PlayAnimationTimeRange(ActivateInAnimation, ActivateInAnimation:GetEndTime() - 0.02, ActivateInAnimation:GetEndTime(), 1, UE.EUMGSequencePlayMode.Forward)
          end
        end
      else
        if tierIndex == completedIndex then
          self.TextNumColorWidgetStr = prefix .. "_Text_Num_ColorAndOpacity"
        end
        self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_ColorAndOpacity", TextColor[1])
        self:SetWidgetLuaBindingValue(prefix .. "_Sw_State_ActiveWidgetIndex", 3)
      end
      self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_Text", thresholds[tierIndex])
      self:SetWidgetLuaBindingValue(prefix .. "_Text_Num_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  local iconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Exploration_Progress/T_UI_Img_Regional_Icon_Explore.T_UI_Img_Regional_Icon_Explore"
  if self.IconLoader then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon)
  end
  self:SetBarProcess(completedIndex, tierCount)
end

function c_UMG_Regional_Progress_Feedback:Common_In_OnAnimationEnd()
  if not bUsePopupAnimation then
    return
  end
  self.bUpdatePercent = true
end

function c_UMG_Regional_Progress_Feedback:Unlock_In_OnAnimationEnd()
  if not bUsePopupAnimation then
    return
  end
  self:PlayAnimation_ReceiveEndByTimer("Common_Out")
end

function c_UMG_Regional_Progress_Feedback:Activate_In_OnAnimationEnd()
  if not bUsePopupAnimation then
    return
  end
  self:PlayAnimation_ReceiveEndByTimer("Common_Out")
end

function c_UMG_Regional_Progress_Feedback:Common_Out_OnAnimationEnd()
  if not bUsePopupAnimation then
    return
  end
  self:ClosePopup()
end

function c_UMG_Regional_Progress_Feedback:OnLoadIcon(texture)
  if texture then
    self:SetWidgetLuaBindingValue("Img_Exploration_SetBrushFromTexture", texture)
  end
end

function c_UMG_Regional_Progress_Feedback:SetSliderVisibility(visibility)
  if self.WidgetBP.Slider_Particle then
    self.WidgetBP.Slider_Particle:SetVisibility(visibility)
  end
  if self.WidgetBP.Slider_Glow_1 then
    self.WidgetBP.Slider_Glow_1:SetVisibility(visibility)
  end
  if self.WidgetBP.Slider_Glow then
    self.WidgetBP.Slider_Glow:SetVisibility(visibility)
  end
end

function c_UMG_Regional_Progress_Feedback:SetBarProcess(completedIndex, maxCount)
  if not self.WidgetBP.Img_Progress_Line then
    return
  end
  local percentData = self:GetCommonPercentData(maxCount)
  if not percentData then
    return
  end
  self.dynMat = self.WidgetBP.Img_Progress_Line:GetDynamicMaterial()
  if not self.dynMat then
    _SP.Logger.LogWarn("c_UMG_Regional_Progress_Feedback:SetBarProcess DynMat nil")
    return
  end
  if completedIndex <= 0 then
    self:SetSliderVisibility(UE.ESlateVisibility.Collapsed)
    self.dynMat:SetScalarParameterValue("Percent", 0)
    return
  end
  self:SetSliderVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.TargetPercent = percentData[completedIndex]
  self.SourcePercent = completedIndex - 1 > 0 and percentData[completedIndex - 1] or 0
  if not self.SourcePercent then
    return
  end
  if self.WidgetBP.Slider_Particle then
    self.WidgetBP.Slider_Particle:SetValue(1 - self.SourcePercent)
  end
  if self.WidgetBP.Slider_Glow_1 then
    self.WidgetBP.Slider_Glow_1:SetValue(self.SourcePercent)
  end
  if self.WidgetBP.Slider_Glow then
    self.WidgetBP.Slider_Glow:SetValue(self.SourcePercent)
  end
  self.dynMat:SetScalarParameterValue("Percent", maxCount <= completedIndex and 1 or self.SourcePercent)
end

function c_UMG_Regional_Progress_Feedback:UpdateBarProcess(TargetPercent)
  if self.WidgetBP.Slider_Particle then
    self.WidgetBP.Slider_Particle:SetValue(1 - TargetPercent)
  end
  if self.WidgetBP.Slider_Glow_1 then
    self.WidgetBP.Slider_Glow_1:SetValue(TargetPercent)
  end
  if self.WidgetBP.Slider_Glow then
    self.WidgetBP.Slider_Glow:SetValue(TargetPercent)
  end
  self.dynMat:SetScalarParameterValue("Percent", TargetPercent)
end

function c_UMG_Regional_Progress_Feedback:GetCommonPercentData(count)
  if not count or count <= 0 then
    return nil
  end
  local maxWidth = self.WidgetBP.MaxWidth
  local childWidth = self.WidgetBP.ItemWidth
  if not (maxWidth and not (maxWidth <= 0) and childWidth) or childWidth <= 0 then
    local percentData = {}
    for i = 1, count do
      percentData[i] = i / count
    end
    return percentData
  end
  local padding = math.max((maxWidth - childWidth * count) * 0.5, 0)
  local percentData = {}
  local curWidth = 0
  for i = 1, count do
    if 1 == i then
      curWidth = curWidth + padding + childWidth * 0.5
    else
      curWidth = curWidth + childWidth
    end
    percentData[i] = curWidth / maxWidth
  end
  return percentData
end

return c_UMG_Regional_Progress_Feedback
