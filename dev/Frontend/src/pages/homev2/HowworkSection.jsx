import { useTranslation } from 'react-i18next';
//components
import { Container, SvgIcon } from "../../components";
//assets
import createProfile from "@/assets/images/pages/imagenes/home/howtoworksection/create-profile.svg";
import chooseTemplate from "@/assets/images/pages/imagenes/home/howtoworksection/choose-template.svg";
import customizeVersion from "@/assets/images/pages/imagenes/home/howtoworksection/customize-version.svg";
import exportApply from "@/assets/images/pages/imagenes/home/howtoworksection/export-apply.svg";

//configuracioniconos
const HOWITWORKS_ICONS = [
    {
        id: "createProfile",
        icon: createProfile,
        color: "bg-elevare-primary-soft text-elevare-primary"
    },
    {
        id: "chooseTemplate",
        icon: chooseTemplate,
        color: "bg-elevare-primary-soft text-elevare-primary",
    },
    {
        id: "customizeVersion",
        icon: customizeVersion,
        color: "bg-elevare-primary-soft text-elevare-primary",
    },
    {
        id: "exportApply",
        icon: exportApply,
        color: "bg-elevare-primary-soft text-elevare-primary"
    }
];

const HowtoWorkSection = () => {
    const { t } = useTranslation("home");

    const howitWorkItems = t("howItWorks.steps", {
        returnObjects: true,
    });

    return(
        <section aria-labelledby="howork-title" className="py-5 font-sans text-elevare-ink">
            <Container>
                <h2 id="howitwork-title" className="font-bold text-2xl sm:text-3xl text-center mb-4">
                    {t("howItWorks.title")}
                </h2>
                <div className="grid gap-0 md:grid-cols-2 md:gap-6 lg:grid-cols-4">
    {howitWorkItems.map((works, index) => {
        const feature = HOWITWORKS_ICONS[index];
        const titleId = `work-${feature.id}-title`;

        return (
            <div
                key={feature.id}
                aria-labelledby={titleId}
                className="flex relative items-start pb-6 gap-x-3 last:pb-0 md:pb-0"
            >
                {index < howitWorkItems.length - 1 && (
                    <span
                        aria-hidden="true"
                        className="absolute left-7 top-14 bottom-0 border-l-2 border-dashed border-elevare-primary-soft md:hidden"
                    />
                )}

                <span
                    aria-hidden="true"
                    className={`grid relative z-10 size-14 shrink-0 place-items-center ${feature.color} rounded-full md:size-16 lg:size-20`}
                >
                    <SvgIcon
                        src={feature.icon}
                        className="size-8 md:size-9 lg:size-11"
                    />
                </span>

                <div className="min-w-0">
                    <h3
                        id={titleId}
                        className="font-display text-lg font-semibold leading-7 text-elevare-ink"
                    >
                        {works.title}
                    </h3>

                    <p className="mt-1 text-sm leading-6 text-elevare-muted sm:text-base">
                        {works.description}
                    </p>
                </div>
            </div>
        );
    })}
</div>
            </Container>
        </section>
    );
}
export default HowtoWorkSection;