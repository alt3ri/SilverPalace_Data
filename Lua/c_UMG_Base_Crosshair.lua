local c_UMG_Base_Crosshair = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Base_Crosshair:OnInitialize()
end

function c_UMG_Base_Crosshair:OnUnInitialize()
end

function c_UMG_Base_Crosshair:OnShow()
end

function c_UMG_Base_Crosshair:OnHidden()
end

function c_UMG_Base_Crosshair:ShowCrosshair(bHas, bSame)
end

function c_UMG_Base_Crosshair:SetCrosshairTranslation(param1)
end

function c_UMG_Base_Crosshair:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Base_Crosshair:ShowCrosshairHit(IsShow)
end

function c_UMG_Base_Crosshair:ShowCrosshairAimAtEnemy(IsAim)
end

function c_UMG_Base_Crosshair:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
end

function c_UMG_Base_Crosshair:SetIsFireFail(isFireFail)
end

function c_UMG_Base_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo)
  local hasSpreadAngle, SpreadAngle = CharacterInfo:GetCurrentWeaponCrosshairSpreadAngle_CPP()
  if hasSpreadAngle and 0 ~= SpreadAngle then
    self:SetCrosshairTranslation(SpreadAngle)
  end
  self:ShowCrosshairShot(CharacterInfo)
  local IsAimAtEnemy = CharacterInfo:IsCurrentWeaponAimAtEnemy_CPP()
  self:ShowCrosshairAimAtEnemy(IsAimAtEnemy)
  if self.ShowCrosshairKillEnemy then
    local bHas, KillAttackIDList = CharacterInfo:GetCurrentCharacterKillAttackIDList()
    if bHas then
      self:ShowCrosshairKillEnemy(KillAttackIDList)
    end
  end
  local IsHit = CharacterInfo:IsCurrentWeaponHitEnemy_CPP()
  self:ShowCrosshairHit(IsHit)
end

return c_UMG_Base_Crosshair
