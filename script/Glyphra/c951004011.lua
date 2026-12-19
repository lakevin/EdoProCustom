--Glyphra Worldglyph
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,2,s.matcheck)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.colinkcon)
	e1:SetValue(function(e,te) return te:IsActivated() and te:GetOwnerPlayer()~=e:GetHandlerPlayer() end)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE|PHASE_STANDBY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.clockcon)
	e2:SetOperation(s.clockop)
	c:RegisterEffect(e2)
	--Administrative state initialization is not an activated Summon effect.
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetLabelObject(e2)
	e3:SetOperation(s.initialize)
	c:RegisterEffect(e3)
end
s.listed_series={Glyphra.SET}
function s.matcheck(g,lc,sumtype,tp)
	return Glyphra.MatchingArrows(g,lc)
end
function s.colinkfilter(c,tp)
	return c:IsControler(tp) and Glyphra.IsArrowTarget(c)
end
function s.colinkcon(e)
	local c=e:GetHandler()
	return c:GetMutualLinkedGroup():IsExists(s.colinkfilter,1,nil,c:GetControler())
end
function s.setprogress(c,ct)
	c:ResetFlagEffect(id)
	c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT,
		1,ct,aux.Stringid(id,ct))
	c:SetTurnCounter(4-ct)
end
function s.initialize(e)
	local c=e:GetHandler()
	if c:IsSummonType(SUMMON_TYPE_LINK) then
		e:GetLabelObject():SetLabel(Duel.GetTurnCount())
		s.setprogress(c,0)
	else
		c:ResetFlagEffect(id)
		c:SetTurnCounter(0)
	end
end
function s.clockcon(e,tp)
	local c=e:GetHandler()
	local ct=c:GetFlagEffectLabel(id)
	return ct~=nil and ct<4 and Duel.IsTurnPlayer(tp) and Duel.GetCurrentPhase()==PHASE_STANDBY and Duel.GetTurnCount()>e:GetLabel()
		and c:IsSummonType(SUMMON_TYPE_LINK) and not c:IsDisabled() and s.colinkcon(e)
end
function s.clockop(e,tp)
	if not s.clockcon(e,tp) then return end
	local c=e:GetHandler()
	local ct=c:GetFlagEffectLabel(id)+1
	s.setprogress(c,ct)
	if ct==4 then Duel.Win(tp,Glyphra.WIN_REASON) end
end
