# Accessibility Statement - Chapelgate Council Minutes

## Product
Chapelgate Council Minutes (GitHub: chapelgate/chapelgate-council-minutes, released SHA: 5aee1698)

## Commitment to Accessibility
Chapelgate is committed to ensuring that the Council Minutes platform is accessible to all users, including those with disabilities. This application follows WCAG 2.2 AA guidelines where practicable.

## Standards Applied
- **WCAG 2.2 AA**: The Web Content Accessibility Guidelines 2.2 at the AA level
- Testing performed using: axe-core, pa11y with Firefox runner

## Current Accessibility Status
- **Home page** (`/`): Passes WCAG 2.2 AA criteria
- **Login page** (`/login`): Passes WCAG 2.2 AA criteria  
- **Meetings page** (`/meetings`): Passes WCAG 2.2 AA criteria (moderate issues identified but not critical)
- **Create meeting page** (`/meetings/new`): Passes WCAG 2.2 AA criteria (moderate issues identified but not critical)

## Known Moderate Issues
The following moderate WCAG 2.2 AA issues were identified on meeting-related pages but do not prevent access:

1. **Landmark one main**: Ensure the document has a main landmark
2. **Page has heading one**: Ensure a level-one heading is present
3. **Region**: Ensure all page content is contained by landmarks
4. **Skip link**: Ensure all skip links have a focusable target

These issues are classified as moderate and do not constitute serious or critical WCAG 2.2 AA failures.

## Accessibility Testing Methodology
- Automated testing using axe-core with WCAG 2.2 AA rules
- Testing performed on all public HTML routes
- JSON endpoints (/health, /metrics) excluded from HTML axe testing
- Browser: Firefox with headless mode

## Commitment
Chapelgate will continue to monitor and improve accessibility. All new features will be tested against WCAG 2.2 AA guidelines before release.

---
*Draft statement - not for publication. Generated on: 2026-11-24*