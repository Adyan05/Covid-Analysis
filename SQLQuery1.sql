-- Initial Explore of the data
--Select * 
--From PortfolioProject..CovidDeaths
--order by 3,4

-- Get rid of empty continent
-- Some shows location but not continent
Select * 
From PortfolioProject..CovidDeaths
Where continent is not null
order by 3,4

--Select *
--From PortfolioProject..CovidVaccinations
--order by 3,4

-- Select data that we are using
SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths
ORDER by 1,2

-- Total cases vs Total Deaths
-- Shows likelihood of dying based on country
SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
Where location like '%malaysia%' AND continent is not null
ORDER by 1,2 

-- Total cases vs Population
-- Shows percentage of population got Covid
SELECT Location, date, population, total_cases,  (total_cases/population) * 100 AS PopulationDeath
FROM PortfolioProject..CovidDeaths
Where location like '%malaysia%'
ORDER by 1,2 

-- Country with highest Infection Rate compared to Population
SELECT Location, population, MAX(total_cases) AS HighestInfectionCount, Max((total_cases/population)) * 100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
GROUP BY location, population
ORDER by PercentPopulationInfected DESC

-- Countries with Highest Death Count per Population
SELECT Location, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
Where continent is not null
GROUP BY continent
ORDER by TotalDeathCount DESC

-- Continent with Highest Death Count per Population
SELECT continent, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
Where continent is not null
GROUP BY continent
ORDER by TotalDeathCount DESC

-- Global Numbers by day
SELECT date, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths as int)) AS TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases) *100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
where continent is not null
GROUP by date
ORDER by 1,2 

-- Global Numbers in total
SELECT SUM(new_cases) AS TotalCases, SUM(cast(new_deaths as int)) AS TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases) *100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
where continent is not null 
ORDER by 1,2 


-- Initial view of both tables combined
SELECT *
FROM PortfolioProject..CovidDeaths dea JOIN PortfolioProject..CovidVaccinations vac
ON dea.location=vac.location AND dea.date=vac.date



-- SELF NOTE: For Total Population vs Vaccinations
--SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingVaccinationCount
-- Partition by = seperates it by location
-- Within that partition by, order by location and date
-- So it patitions and sort it by location and date

--Use CTE using a premade column as another column
--Number of columns in CTE has to be the same as in the table
With PopvsVac (Continent, Location, Date, Population, new_vaccination, RollingVaccinationCount)
AS (
-- Total Population vs Vaccinations
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingVaccinationCount
FROM PortfolioProject..CovidDeaths dea JOIN PortfolioProject..CovidVaccinations vac
ON dea.location=vac.location AND dea.date=vac.date
WHERE dea.continent is not NULL
)
SELECT *, (RollingVaccinationCount/Population) * 100 AS VaccinationPercentage
From PopvsVac

-- Temp Table
DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingVaccinationCount numeric
)
Insert Into #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingVaccinationCount
FROM PortfolioProject..CovidDeaths dea JOIN PortfolioProject..CovidVaccinations vac
ON dea.location=vac.location AND dea.date=vac.date
WHERE dea.continent is not NULL

SELECT *, (RollingVaccinationCount/Population) * 100 AS VaccinationPercentage
From #PercentPopulationVaccinated

DROP VIEW if exists PercentPopulationVaccinated;
GO 
Create View PercentPopulationVaccinated as 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingVaccinationCount
FROM PortfolioProject..CovidDeaths dea JOIN PortfolioProject..CovidVaccinations vac
ON dea.location=vac.location AND dea.date=vac.date
WHERE dea.continent is not NULL

SELECT * FROM PercentPopulationVaccinated