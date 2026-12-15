local c_UMG_Base_Crosshair_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Base_Crosshair_V2:OnInitialize()
end

function c_UMG_Base_Crosshair_V2:OnUnInitialize()
end

function c_UMG_Base_Crosshair_V2:OnShow()
end

function c_UMG_Base_Crosshair_V2:OnHidden()
end

function c_UMG_Base_Crosshair_V2:ShowCrosshair(bHas, bSame)
end

function c_UMG_Base_Crosshair_V2:SetCrosshairTranslation(param1)
end

function c_UMG_Base_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Base_Crosshair_V2:ShowCrosshairHit(IsShow)
end

function c_UMG_Base_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
end

function c_UMG_Base_Crosshair_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
end

function c_UMG_Base_Crosshair_V2:SetIsFireFail(isFireFail)
end

function c_UMG_Base_Crosshair_V2:UpdateCrosshairInfoByTick(CharacterInfo)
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

return c_UMG_Base_Crosshair_V2
