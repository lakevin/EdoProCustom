--Glyphra Animus
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.placetg)
	e1:SetOperation(s.placeop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.spellcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.monstercon)
	e3:SetCountLimit(1,{id,2})
	e3:SetTarget(s.linktg)
	e3:SetOperation(s.linkop)
	c:RegisterEffect(e3)
end
s.listed_series={Glyphra.SET}
function s.spellcon(e)
	local c=e:GetHandler()
	return c:IsFaceup() and c:IsSpell() and c:IsType(TYPE_CONTINUOUS)
end
function s.monstercon(e)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsMonster()
end
function s.placetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Glyphra.CanPlace(e:GetHandler()) end
end
function s.placeop(e,tp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsControler(tp) and c:IsLocation(LOCATION_HAND) then
		Glyphra.PlaceAsSpell(c,e,tp)
	end
end
function s.zones(tp)
	local zone=0
	local g=Duel.GetMatchingGroup(Glyphra.IsArrowTarget,tp,LOCATION_SZONE,0,nil)
	for tc in g:Iter() do zone=zone|tc:GetLinkedZone(tp) end
	return zone&ZONES_MMZ
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local zone=s.zones(tp)
	if chk==0 then return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_SZONE)
end
function s.spop(e,tp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and s.spellcon(e)) then return end
	local zone=s.zones(tp)
	if zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0 then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end
function s.storedfilter(c)
	return c:IsFaceup() and Glyphra.IsLinkCard(c) and c:Level()==1 and c:IsSpell() and c:IsType(TYPE_CONTINUOUS)
end
function s.linkfilter(c)
	return c:IsSetCard(Glyphra.SET) and c:IsLinkMonster() and c:GetLink()==2 and c:IsLinkSummonable()
end
--Scoped extra materials follow Basiltrice's native Link procedure pattern.
--The marker also releases only Glyphra's own stored-material prohibition.
function s.tempregister(e,tp)
	local extra=Effect.CreateEffect(e:GetHandler())
	extra:SetType(EFFECT_TYPE_FIELD)
	extra:SetCode(EFFECT_EXTRA_MATERIAL)
	extra:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_SET_AVAILABLE)
	extra:SetTargetRange(1,0)
	extra:SetOperation(aux.TRUE)
	extra:SetValue(s.extraval)
	extra:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(extra,tp)
	return {extra}
end
function s.extraval(chk,sumtype,e,...)
	if chk==0 then
		local tp,sc=...
		if sumtype~=SUMMON_TYPE_LINK or not (sc and sc:IsSetCard(Glyphra.SET) and sc:IsLinkMonster() and sc:GetLink()==2) then
			return Group.CreateGroup()
		end
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
		return Duel.GetMatchingGroup(s.storedfilter,tp,LOCATION_SZONE,0,nil)
	elseif chk==2 then
		Duel.ResetFlagEffect(e:GetHandlerPlayer(),id)
	end
end
function s.cleanup(effects,tp)
	for _,te in ipairs(effects) do te:Reset() end
	Duel.ResetFlagEffect(tp,id)
end
function s.linktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local effects=s.tempregister(e,tp)
		local res=Duel.IsExistingMatchingCard(s.linkfilter,tp,LOCATION_EXTRA,0,1,nil)
		s.cleanup(effects,tp)
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.linkop(e,tp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsControler(tp) and s.monstercon(e)) then return end
	local effects=s.tempregister(e,tp)
	local g=Duel.GetMatchingGroup(s.linkfilter,tp,LOCATION_EXTRA,0,nil)
	if #g==0 then s.cleanup(effects,tp) return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=g:Select(tp,1,1,nil):GetFirst()
	if not sc then s.cleanup(effects,tp) return end
	--Keep permission through native material selection, then remove it before
	--the Summon-success triggers. A failed/cancelled procedure is also cleaned.
	local finish=Effect.CreateEffect(c)
	finish:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	finish:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	finish:SetCode(EVENT_SPSUMMON)
	finish:SetCondition(function(e,tp,eg) return eg:IsContains(sc) end)
	finish:SetOperation(function(e)
		s.cleanup(effects,tp)
		e:Reset()
	end)
	finish:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(finish,tp)
	local chainend=finish:Clone()
	chainend:SetCode(EVENT_CHAIN_END)
	chainend:SetCondition(aux.TRUE)
	chainend:SetOperation(function(e)
		s.cleanup(effects,tp)
		finish:Reset()
		e:Reset()
	end)
	Duel.RegisterEffect(chainend,tp)
	Duel.LinkSummon(tp,sc)
end
