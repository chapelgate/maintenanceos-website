import {
  marketingFeatureStatusLabel,
  type MarketingCardStatus,
} from "@/config/phone-ai-features";

/**
 * Honesty taxonomy chip for marketing cards and HIW steps.
 * VERIFIED = solid subtle blue. UNDER TEST = outline / warm-neutral.
 * Colour is not the only signal — label text is always present.
 */
export function FeatureStatusChip({ status }: { status: MarketingCardStatus }) {
  const label = marketingFeatureStatusLabel[status];
  const tone =
    status === "VERIFIED"
      ? "feature-status-chip feature-status-chip--verified"
      : "feature-status-chip feature-status-chip--under-test";
  const markTone =
    status === "VERIFIED"
      ? "feature-status-mark feature-status-mark--verified"
      : "feature-status-mark feature-status-mark--preview";

  return (
    <span className={tone}>
      <span aria-hidden="true" className={markTone} />
      {label}
    </span>
  );
}
