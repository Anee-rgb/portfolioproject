
use Portfolio_project; 
select * from Portfolio_project.dbo.CovidDeaths$
order by 3,4;
-- Total cases vs total deaths;
select location, date , total_cases , total_deaths, (total_deaths/total_cases)*100 
as death_percentage from CovidDeaths$
where location like '%states%'
order by 1, 2;

-- shows what percentage of people has gotten covid.
select location, date , population , total_cases, (total_cases/population)*100 as infectedpercentage
from CovidDeaths$
where location like '%states%'
order by location, date;


-- Looking at countries with highest infection rate compared to population
select location , population , max(total_cases) as highestinfectedcount, max((total_cases/population)*100)as infectedpercentage
from CovidDeaths$
group by location, population
order by infectedpercentage desc;
-- Looking at countries with highest death count compared to population
select location, population, max(cast(total_deaths as int)) as max_deaths
from CovidDeaths$
group by location, population
order by max_deaths desc;

-- let's break things by continent

-- showing continents with highest death count per population.

select continent , max(cast(total_deaths as int)) as max_deaths from CovidDeaths$
where continent is not null
group by continent
order by max_deaths desc;


-- global numbers

select date , sum(new_cases) as total_cases ,  sum(cast(new_deaths as int)) as total_deaths, 
 sum(cast(new_deaths as int))/ sum(new_cases) as death_percentage 
from Coviddeaths$
where continent is not null
group by date
order by death_percentage;


-- Total population vs vaccinations;

select dea.continent , dea.location , dea.date , dea.population , vac.new_vaccinations, 
sum(coalesce(cast(vac.new_vaccinations as bigint),0)) 
over(partition by dea.location order by dea.date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
as cumulative_sum
from CovidDeaths$ dea
join Covidvacciation$ vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2, 3;

select * from CovidDeaths$; 
select * from Covidvacciation$;

sp_help 'CovidVacciation$'

WITH v AS (  -- one row per (location,date)
  SELECT
    location,
    date,
    SUM(CAST(new_vaccinations AS bigint)) AS new_vaccinations
  FROM Covidvacciation$            -- note your table name
  GROUP BY location, date
),
d AS (  -- one row per (location,date)
  SELECT
    continent,
    location,
    date,
    MAX(population) AS population
  FROM CovidDeaths$
  WHERE continent IS NOT NULL
  GROUP BY continent, location, date
)
SELECT
  d.continent,
  d.location,
  d.date,
  d.population,
  v.new_vaccinations,
  SUM(COALESCE(v.new_vaccinations, 0)) 
    OVER (PARTITION BY d.location ORDER BY d.date
          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_sum
FROM d
LEFT JOIN v
  ON d.location = v.location
 AND d.date = v.date
ORDER BY d.location, d.date;
