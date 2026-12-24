-- Ambush Synchronization
local s,id=GetID()
local SET_CRYSTADEL=0x9614
Duel.LoadScript("ReflexxionsAux.lua")
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_CRYSTADEL}
function s.matfilter(c,e)
	return c:IsOriginalType(TYPE_MONSTER) and c:IsAmbushMonster() and c:GetOriginalLevel()>0
		and c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
		and (not c:IsLocation(LOCATION_GRAVE) or not Duel.IsPlayerAffectedByEffect(c:GetControler(),CARD_SPIRIT_ELIMINATION))
end
function s.matgroup(e,tp)
	return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,0,nil,e)
end
function s.rescon(sc)
	return function(sg,e,tp)
		return sg:FilterCount(Card.IsOriginalType,nil,TYPE_TUNER)==1
			and sg:GetSum(Card.GetOriginalLevel)==sc:GetLevel()
			and Duel.GetLocationCountFromEx(tp,tp,sg,sc)>0
	end
end
function s.synfilter(c,e,tp,mg)
	return c:IsType(TYPE_SYNCHRO) and c:IsAmbushMonster() and c:IsRace(RACE_FIEND|RACE_DRAGON)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		and aux.SelectUnselectGroup(mg,e,tp,2,2,s.rescon(c),0)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.matgroup(e,tp)) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local mg=s.matgroup(e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst()
	if not sc then return end
	local sg=aux.SelectUnselectGroup(mg,e,tp,2,2,s.rescon(sc),1,tp,HINTMSG_REMOVE)
	if #sg~=2 then return end
	sc:SetMaterial(sg)
	if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_SYNCHRO)~=2
		or sg:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)~=2 then return end
	Duel.BreakEffect()
	if Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
