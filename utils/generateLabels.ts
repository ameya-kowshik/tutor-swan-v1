// utils/generateAcademicGroupLabel.ts

/**
 * Generates an academic group label depending on institute type.
 * 
 * @param instituteType - "school" or "college"
 * @param year - Academic year (e.g. "First Year", "10")
 * @param department - Department name/shortcode (e.g. "CSE") - used only for colleges
 * @param section - Section identifier (e.g. "A")
 * @returns A combined label string
 */
export function generateAcademicGroupLabel(
    instituteType: "school" | "college",
    year: string | number,
    department: string | null,
    section: string
  ): string {
    const cleanYear = String(year).trim();
    const cleanSection = section.trim();
  
    if (instituteType === "college") {
      if (!department) {
        throw new Error("Department is required for college academic groups.");
      }
      const cleanDept = department.trim();
      return `${cleanYear} - ${cleanDept} - ${cleanSection}`;
    }
  
    // For schools: Year and Section only
    return `${cleanYear} - ${cleanSection}`;
  }
  