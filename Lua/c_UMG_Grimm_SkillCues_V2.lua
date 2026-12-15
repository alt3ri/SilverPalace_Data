local c_UMG_Grimm_SkillCues_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MaxEBatteryNum = 3
local EPS = 1.0E-4

function c_UMG_Grimm_SkillCues_V2:OnInitialize()
end

function c_UMG_Grimm_SkillCues_V2:OnUnInitialize()
end

function c_UMG_Grimm_SkillCues_V2:OnHidden()
  self.ResetAllState = false
end

function c_UMG_Grimm_SkillCues_V2:OnShow()
  self.ResetAllState = true
end

function c_UMG_Grimm_SkillCues_V2:UpdateEnergyInfoByTick(InPercent)
  self:ResetAllStates(InPercent)
  self:TryPlayBatteryAminByNum(InPercent)
end

function c_UMG_Grimm_SkillCues_V2:TryPlayBatteryAminByNum(InPercent)
  local Num = math.floor((InPercent + EPS) * MaxEBatteryNum)
  self.LastBatteryNum = self.LastBatteryNum or 0
  if Num ~= self.LastBatteryNum then
    if Num > self.LastBatteryNum then
      for i = self.LastBatteryNum + 1, Num do
        local Widget = self.WidgetBP["UMG_Grimm_Bullet0" .. math.floor(i)]
        if Widget then
          Widget:StopAnimation(Widget.Bullet_Empty)
          Widget:PlayAnimation(Widget.Bullet_Highlight)
        end
      end
    else
      for i = Num + 1, self.LastBatteryNum do
        local Widget = self.WidgetBP["UMG_Grimm_Bullet0" .. math.floor(i)]
        if Widget then
          Widget:StopAnimation(Widget.Bullet_Highlight)
          Widget:PlayAnimation(Widget.Bullet_Empty)
        end
      end
    end
    self.LastBatteryNum = Num
  end
end

function c_UMG_Grimm_SkillCues_V2:ResetAllStates(InPercent)
  if not self.ResetAllState then
    return
  end
  self.ResetAllState = false
  local Num = math.floor((InPercent + EPS) * MaxEBatteryNum)
  self.LastBatteryNum = Num
  for i = 1, MaxEBatteryNum do
    local Widget = self.WidgetBP["UMG_Grimm_Bullet0" .. math.floor(i)]
    if i <= Num then
      self:PlayAnimationLastFrame(Widget, "Bullet_Highlight")
    else
      self:PlayAnimationLastFrame(Widget, "Bullet_Empty")
    end
  end
end

function c_UMG_Grimm_SkillCues_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

return c_UMG_Grimm_SkillCues_V2
